#include "texture_rgba_renderer/texture_rgba_renderer_plugin_c_api.h"

#include <d3d11.h>
#include <dxgi.h>
#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <flutter/standard_method_codec.h>
#include <flutter/texture_registrar.h>
#include <wrl/client.h>

#include <atomic>

#include "../native/pixel_buffer.h"

namespace {

using Microsoft::WRL::ComPtr;

struct Surface {
  ComPtr<ID3D11Texture2D> texture;
  FlutterDesktopGpuSurfaceDescriptor description{};
};

class D3d11Texture {
 public:
  explicit D3d11Texture(flutter::TextureRegistrar* registrar)
      : registrar_(registrar),
        texture_(flutter::GpuSurfaceTexture(kFlutterDesktopGpuSurfaceTypeDxgiSharedHandle,
            [this](size_t, size_t) {
              std::lock_guard<std::mutex> lock(mutex_);
              // Flutter reads the descriptor after the callback returns. Keep
              // this surface until the next callback on the raster thread.
              presented_ = surface_;
              return presented_ ? &presented_->description : nullptr;
            })),
        id_(registrar->RegisterTexture(&texture_)) {}

  int64_t id() const { return id_; }

  void Submit(ID3D11Texture2D* source) {
    std::lock_guard<std::mutex> lock(mutex_);
    if (closed_) return;

    D3D11_TEXTURE2D_DESC input{};
    source->GetDesc(&input);
    if (input.Format != DXGI_FORMAT_B8G8R8A8_UNORM || input.ArraySize != 1 ||
        input.MipLevels != 1 || input.SampleDesc.Count != 1) {
      return;
    }

    ComPtr<ID3D11Device> device;
    source->GetDevice(&device);
    if (!surface_ || device.Get() != device_.Get() ||
        input.Width != surface_->description.width ||
        input.Height != surface_->description.height) {
      auto candidate = std::make_shared<Surface>();
      D3D11_TEXTURE2D_DESC shared = input;
      shared.Usage = D3D11_USAGE_DEFAULT;
      shared.CPUAccessFlags = 0;
      shared.BindFlags = D3D11_BIND_RENDER_TARGET | D3D11_BIND_SHADER_RESOURCE;
      shared.MiscFlags = D3D11_RESOURCE_MISC_SHARED;
      if (FAILED(device->CreateTexture2D(&shared, nullptr, &candidate->texture))) return;

      ComPtr<IDXGIResource> resource;
      HANDLE handle = nullptr;
      if (FAILED(candidate->texture.As(&resource)) ||
          FAILED(resource->GetSharedHandle(&handle)) || !handle) {
        return;
      }

      candidate->description.struct_size = sizeof(candidate->description);
      candidate->description.handle = handle;
      candidate->description.width = candidate->description.visible_width = input.Width;
      candidate->description.height = candidate->description.visible_height = input.Height;
      candidate->description.format = kFlutterDesktopPixelFormatBGRA8888;
      device->GetImmediateContext(context_.ReleaseAndGetAddressOf());
      device_ = std::move(device);
      surface_ = std::move(candidate);
    }

    context_->CopyResource(surface_->texture.Get(), source);
    context_->Flush();
    registrar_->MarkTextureFrameAvailable(id_);
  }

  void Close(const std::shared_ptr<D3d11Texture>& keep_alive) {
    {
      std::lock_guard<std::mutex> lock(mutex_);
      closed_ = true;
    }
    registrar_->UnregisterTexture(id_, [keep_alive] {});
  }

 private:
  flutter::TextureRegistrar* registrar_;
  std::mutex mutex_;
  bool closed_ = false;
  ComPtr<ID3D11Device> device_;
  ComPtr<ID3D11DeviceContext> context_;
  std::shared_ptr<Surface> surface_;
  std::shared_ptr<Surface> presented_;
  flutter::TextureVariant texture_;
  const int64_t id_;
};

rustviewer::TextureHandles<D3d11Texture> handles;
std::atomic<int64_t> adapter_luid{0};

class D3d11TexturePlugin final : public flutter::Plugin {
 public:
  explicit D3d11TexturePlugin(flutter::PluginRegistrarWindows* registrar)
      : registrar_(registrar->texture_registrar()),
        channel_(registrar->messenger(), "com.blue.rustviewer/d3d11_texture",
                 &flutter::StandardMethodCodec::GetInstance()) {
    auto* view = registrar->GetView();
    if (auto* adapter = view ? view->GetGraphicsAdapter() : nullptr) {
      DXGI_ADAPTER_DESC description{};
      if (SUCCEEDED(adapter->GetDesc(&description))) {
        const LUID luid = description.AdapterLuid;
        const uint64_t bits = (static_cast<uint64_t>(static_cast<uint32_t>(luid.HighPart)) << 32) |
                              luid.LowPart;
        adapter_luid.store(static_cast<int64_t>(bits));
      }
    }

    channel_.SetMethodCallHandler([this](const auto& call, auto result) {
      const auto& method = call.method_name();
      if (method == "registerTexture") {
        auto texture = std::make_shared<D3d11Texture>(registrar_);
        const int64_t id = texture->id();
        if (id == -1) {
          result->Error("register_texture", "Could not register a D3D11 texture");
          return;
        }
        const auto handle = handles.Insert(std::move(texture));
        textures_.emplace(id, handle);
        result->Success(flutter::EncodableValue(flutter::EncodableList{
            flutter::EncodableValue(id),
            flutter::EncodableValue(static_cast<int64_t>(handle))}));
      } else if (method == "unregisterTexture") {
        const auto* id = call.arguments();
        if (!id || (!std::holds_alternative<int32_t>(*id) &&
                    !std::holds_alternative<int64_t>(*id))) {
          result->Error("invalid_id", "An integer texture ID is required");
          return;
        }
        const auto entry = textures_.find(id->LongValue());
        if (entry != textures_.end()) {
          CloseTexture(entry->second);
          textures_.erase(entry);
        }
        result->Success();
      } else {
        result->NotImplemented();
      }
    });
  }

  ~D3d11TexturePlugin() override {
    // Flutter disconnects its messenger before destroying registered plugins.
    for (const auto& entry : textures_) CloseTexture(entry.second);
  }

 private:
  static void CloseTexture(uintptr_t handle) {
    auto texture = handles.Find(handle);
    handles.Remove(handle);
    texture->Close(texture);
  }

  flutter::TextureRegistrar* registrar_;
  flutter::MethodChannel<> channel_;
  std::unordered_map<int64_t, uintptr_t> textures_;
};

}  // namespace

void RegisterD3d11TexturePlugin(flutter::PluginRegistrarWindows* registrar) {
  registrar->AddPlugin(std::make_unique<D3d11TexturePlugin>(registrar));
}

extern "C" RUSTVIEWER_TEXTURE_EXPORT void RustViewerD3d11TextureSubmit(
    void* handle, void* source) {
  if (!source) return;
  if (auto texture = handles.Find(reinterpret_cast<uintptr_t>(handle))) {
    texture->Submit(static_cast<ID3D11Texture2D*>(source));
  }
}

extern "C" RUSTVIEWER_TEXTURE_EXPORT int64_t RustViewerD3d11TextureAdapterLuid() {
  return adapter_luid.load();
}
