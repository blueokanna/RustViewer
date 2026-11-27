#include "texture_rgba_renderer/texture_rgba_renderer_plugin_c_api.h"

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <flutter/standard_method_codec.h>
#include <flutter/texture_registrar.h>

#include <optional>

#include "../native/pixel_buffer.h"

void RegisterD3d11TexturePlugin(flutter::PluginRegistrarWindows* registrar);

namespace {

using rustviewer::PixelBuffer;
using rustviewer::PixelFrame;

struct PixelBufferLease {
  explicit PixelBufferLease(std::shared_ptr<const PixelFrame> frame)
      : frame(std::move(frame)),
        buffer{this->frame->pixels.data(), this->frame->width,
               this->frame->height, Release, this} {}

  static void Release(void* context) {
    delete static_cast<PixelBufferLease*>(context);
  }

  std::shared_ptr<const PixelFrame> frame;
  FlutterDesktopPixelBuffer buffer;
};

class Texture {
 public:
  explicit Texture(flutter::TextureRegistrar* registrar)
      : registrar_(registrar),
        texture_(flutter::PixelBufferTexture([pixels = pixels_](size_t, size_t) {
          auto frame = pixels->Latest();
          return frame ? &(new PixelBufferLease(std::move(frame)))->buffer
                       : nullptr;
        })),
        id_(registrar->RegisterTexture(&texture_)) {}

  int64_t id() const { return id_; }

  void Submit(const uint8_t* bytes, int length, int width, int height,
              int alignment) {
    std::lock_guard<std::mutex> lock(lifetime_);
    if (!closed_ && pixels_->Submit(bytes, length, width, height, alignment)) {
      registrar_->MarkTextureFrameAvailable(id_);
    }
  }

  void Close(const std::shared_ptr<Texture>& keep_alive) {
    {
      std::lock_guard<std::mutex> lock(lifetime_);
      closed_ = true;
    }
    registrar_->UnregisterTexture(id_, [keep_alive] {});
  }

 private:
  flutter::TextureRegistrar* registrar_;
  std::shared_ptr<PixelBuffer> pixels_ = std::make_shared<PixelBuffer>();
  flutter::TextureVariant texture_;
  const int64_t id_;
  std::mutex lifetime_;
  bool closed_ = false;
};

rustviewer::TextureHandles<Texture> handles;

class TexturePlugin final : public flutter::Plugin {
 public:
  explicit TexturePlugin(flutter::PluginRegistrarWindows* registrar)
      : registrar_(registrar->texture_registrar()),
        channel_(registrar->messenger(), "texture_rgba_renderer",
                 &flutter::StandardMethodCodec::GetInstance()) {
    channel_.SetMethodCallHandler([this](const auto& call, auto result) {
      const auto* args = std::get_if<flutter::EncodableMap>(call.arguments());
      std::optional<int64_t> key;
      if (args) {
        const auto entry = args->find(flutter::EncodableValue("key"));
        if (entry != args->end() && (std::holds_alternative<int32_t>(entry->second) ||
                                    std::holds_alternative<int64_t>(entry->second))) {
          key = entry->second.LongValue();
        }
      }
      if (!key) {
        result->Error("invalid_key", "An integer texture key is required");
        return;
      }

      const auto entry = textures_.find(*key);
      const auto& method = call.method_name();
      if (method == "createTexture") {
        int64_t id = -1;
        if (entry == textures_.end()) {
          auto texture = std::make_shared<Texture>(registrar_);
          id = texture->id();
          if (id != -1) textures_.emplace(*key, handles.Insert(std::move(texture)));
        }
        result->Success(flutter::EncodableValue(id));
      } else if (method == "getTexturePtr") {
        const int64_t handle = entry == textures_.end() ? 0 : entry->second;
        result->Success(flutter::EncodableValue(handle));
      } else if (method == "closeTexture") {
        const bool found = entry != textures_.end();
        if (found) {
          auto texture = handles.Find(entry->second);
          handles.Remove(entry->second);
          textures_.erase(entry);
          texture->Close(texture);
        }
        result->Success(flutter::EncodableValue(found));
      } else {
        result->NotImplemented();
      }
    });
  }

  ~TexturePlugin() override {
    // Flutter disconnects its messenger before destroying registered plugins.
    for (const auto& entry : textures_) {
      auto texture = handles.Find(entry.second);
      handles.Remove(entry.second);
      texture->Close(texture);
    }
  }

 private:
  flutter::TextureRegistrar* registrar_;
  flutter::MethodChannel<> channel_;
  std::unordered_map<int64_t, uintptr_t> textures_;
};

}  // namespace

void TextureRgbaRendererPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  auto* windows_registrar = flutter::PluginRegistrarManager::GetInstance()
      ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar);
  windows_registrar->AddPlugin(std::make_unique<TexturePlugin>(windows_registrar));
  RegisterD3d11TexturePlugin(windows_registrar);
}

extern "C" RUSTVIEWER_TEXTURE_EXPORT void FlutterRgbaRendererPluginOnRgba(
    void* handle, const uint8_t* bytes, int length, int width, int height,
    int alignment) {
  if (auto texture = handles.Find(reinterpret_cast<uintptr_t>(handle))) {
    texture->Submit(bytes, length, width, height, alignment);
  }
}
