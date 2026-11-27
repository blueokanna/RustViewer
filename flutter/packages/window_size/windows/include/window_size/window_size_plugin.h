#pragma once

#include <flutter_plugin_registrar.h>

#ifdef RUSTVIEWER_SCREEN_PLUGIN
#define RUSTVIEWER_SCREEN_EXPORT __declspec(dllexport)
#else
#define RUSTVIEWER_SCREEN_EXPORT __declspec(dllimport)
#endif

#ifdef __cplusplus
extern "C" {
#endif

RUSTVIEWER_SCREEN_EXPORT void WindowSizePluginRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar);

#ifdef __cplusplus
}
#endif
