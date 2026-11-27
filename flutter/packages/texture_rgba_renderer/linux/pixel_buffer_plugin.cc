#include "texture_rgba_renderer/texture_rgba_renderer_plugin.h"

#include <atomic>

#include "../native/pixel_buffer.h"

namespace {

using rustviewer::PixelBuffer;
using rustviewer::PixelFrame;

struct TexturePixels {
  PixelBuffer frames;
  // Flutter consumes the bytes on the raster thread after copy_pixels returns.
  std::shared_ptr<const PixelFrame> presented;
};

struct RvPixelTexture {
  FlPixelBufferTexture parent_instance;
  TexturePixels* pixels;
};

struct RvPixelTextureClass {
  FlPixelBufferTextureClass parent_class;
};

G_DEFINE_TYPE(RvPixelTexture, rv_pixel_texture, fl_pixel_buffer_texture_get_type())

void rv_pixel_texture_init(RvPixelTexture* texture) {
  texture->pixels = new TexturePixels;
}

void rv_pixel_texture_class_init(RvPixelTextureClass* klass) {
  G_OBJECT_CLASS(klass)->finalize = +[](GObject* object) {
    delete reinterpret_cast<RvPixelTexture*>(object)->pixels;
    G_OBJECT_CLASS(rv_pixel_texture_parent_class)->finalize(object);
  };
  FL_PIXEL_BUFFER_TEXTURE_CLASS(klass)->copy_pixels = +[](
      FlPixelBufferTexture* texture, const uint8_t** data, uint32_t* width,
      uint32_t* height, GError**) -> gboolean {
    auto& pixels = *reinterpret_cast<RvPixelTexture*>(texture)->pixels;
    pixels.presented = pixels.frames.Latest();
    if (pixels.presented) {
      *data = pixels.presented->pixels.data();
      *width = pixels.presented->width;
      *height = pixels.presented->height;
    } else {
      static constexpr uint8_t transparent[] = {0, 0, 0, 0};
      *data = transparent;
      *width = *height = 1;
    }
    return TRUE;
  };
}

class Texture : public std::enable_shared_from_this<Texture> {
 public:
  explicit Texture(FlTextureRegistrar* registrar)
      : registrar_(FL_TEXTURE_REGISTRAR(g_object_ref(registrar))),
        texture_(reinterpret_cast<RvPixelTexture*>(
            g_object_new(rv_pixel_texture_get_type(), nullptr))) {}

  ~Texture() {
    g_object_unref(texture_);
    g_object_unref(registrar_);
  }

  int64_t Register() {
    return fl_texture_registrar_register_texture(registrar_, FL_TEXTURE(texture_))
        ? fl_texture_get_id(FL_TEXTURE(texture_)) : -1;
  }

  void Submit(const uint8_t* bytes, int length, int width, int height,
              int alignment) {
    if (!active_ || !texture_->pixels->frames.Submit(bytes, length, width,
                                                       height, alignment) ||
        notification_pending_.exchange(true)) {
      return;
    }
    g_idle_add_full(G_PRIORITY_DEFAULT,
        +[](gpointer data) -> gboolean {
          auto texture = static_cast<std::weak_ptr<Texture>*>(data)->lock();
          if (texture) {
            texture->notification_pending_ = false;
            if (texture->active_) {
              fl_texture_registrar_mark_texture_frame_available(
                  texture->registrar_, FL_TEXTURE(texture->texture_));
            }
          }
          return G_SOURCE_REMOVE;
        }, new std::weak_ptr<Texture>(weak_from_this()),
        +[](gpointer data) { delete static_cast<std::weak_ptr<Texture>*>(data); });
  }

  void Stop() { active_ = false; }

  void Close() {
    Stop();
    fl_texture_registrar_unregister_texture(registrar_, FL_TEXTURE(texture_));
  }

 private:
  FlTextureRegistrar* registrar_;
  RvPixelTexture* texture_;
  std::atomic<bool> active_{true};
  std::atomic<bool> notification_pending_{false};
};

rustviewer::TextureHandles<Texture> handles;

struct TexturePlugin {
  FlTextureRegistrar* registrar;
  std::unordered_map<int64_t, uintptr_t> textures;
};

void handle_call(FlMethodChannel*, FlMethodCall* call, gpointer user_data) {
  auto& plugin = *static_cast<TexturePlugin*>(user_data);
  FlValue* args = fl_method_call_get_args(call);
  const auto* method = fl_method_call_get_name(call);
  FlValue* key_value = args && fl_value_get_type(args) == FL_VALUE_TYPE_MAP
      ? fl_value_lookup_string(args, "key") : nullptr;
  if (!key_value || fl_value_get_type(key_value) != FL_VALUE_TYPE_INT) {
    fl_method_call_respond_error(call, "invalid_key", "An integer texture key is required",
                                 nullptr, nullptr);
    return;
  }

  const int64_t key = fl_value_get_int(key_value);
  const auto entry = plugin.textures.find(key);
  g_autoptr(FlValue) value = nullptr;
  if (g_str_equal(method, "createTexture")) {
    int64_t id = -1;
    if (entry == plugin.textures.end()) {
      auto texture = std::make_shared<Texture>(plugin.registrar);
      id = texture->Register();
      if (id != -1) plugin.textures.emplace(key, handles.Insert(std::move(texture)));
    }
    value = fl_value_new_int(id);
  } else if (g_str_equal(method, "getTexturePtr")) {
    value = fl_value_new_int(entry == plugin.textures.end() ? 0 : entry->second);
  } else if (g_str_equal(method, "closeTexture")) {
    const bool found = entry != plugin.textures.end();
    if (found) {
      auto texture = handles.Find(entry->second);
      handles.Remove(entry->second);
      plugin.textures.erase(entry);
      texture->Close();
    }
    value = fl_value_new_bool(found);
  } else {
    fl_method_call_respond_not_implemented(call, nullptr);
    return;
  }
  fl_method_call_respond_success(call, value, nullptr);
}

void destroy_plugin(gpointer data) {
  auto* plugin = static_cast<TexturePlugin*>(data);
  for (const auto& entry : plugin->textures) {
    handles.Find(entry.second)->Stop();
    handles.Remove(entry.second);
  }
  g_object_unref(plugin->registrar);
  delete plugin;
}

}  // namespace

void texture_rgba_renderer_plugin_register_with_registrar(FlPluginRegistrar* registrar) {
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  g_autoptr(FlMethodChannel) channel = fl_method_channel_new(
      fl_plugin_registrar_get_messenger(registrar), "texture_rgba_renderer",
      FL_METHOD_CODEC(codec));
  auto* plugin = new TexturePlugin{
      FL_TEXTURE_REGISTRAR(g_object_ref(fl_plugin_registrar_get_texture_registrar(registrar))),
      {}};
  fl_method_channel_set_method_call_handler(channel, handle_call, plugin, destroy_plugin);
}

extern "C" G_MODULE_EXPORT void FlutterRgbaRendererPluginOnRgba(
    void* handle, const uint8_t* bytes, int length, int width, int height,
    int alignment) {
  if (auto texture = handles.Find(reinterpret_cast<uintptr_t>(handle))) {
    texture->Submit(bytes, length, width, height, alignment);
  }
}
