#ifndef RUSTVIEWER_TEXTURE_RGBA_RENDERER_WINDOWS_H_
#define RUSTVIEWER_TEXTURE_RGBA_RENDERER_WINDOWS_H_

#include <flutter_plugin_registrar.h>

#ifdef RUSTVIEWER_TEXTURE_PLUGIN
#define RUSTVIEWER_TEXTURE_EXPORT __declspec(dllexport)
#else
#define RUSTVIEWER_TEXTURE_EXPORT __declspec(dllimport)
#endif

#ifdef __cplusplus
extern "C" {
#endif

RUSTVIEWER_TEXTURE_EXPORT void TextureRgbaRendererPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar);

#ifdef __cplusplus
}
#endif

#endif  // RUSTVIEWER_TEXTURE_RGBA_RENDERER_WINDOWS_H_
