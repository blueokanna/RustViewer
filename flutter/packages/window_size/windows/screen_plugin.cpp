#include "window_size/window_size_plugin.h"

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <flutter/standard_method_codec.h>
#include <windows.h>

namespace {

using flutter::EncodableList;
using flutter::EncodableMap;
using flutter::EncodableValue;

EncodableValue Bounds(const RECT& rect) {
  return EncodableValue(EncodableList{
      EncodableValue(static_cast<int>(rect.left)),
      EncodableValue(static_cast<int>(rect.top)),
      EncodableValue(static_cast<int>(rect.right)),
      EncodableValue(static_cast<int>(rect.bottom)),
  });
}

EncodableValue Screen(HMONITOR monitor) {
  MONITORINFO info{};
  info.cbSize = sizeof(info);
  if (!monitor || !GetMonitorInfoW(monitor, &info)) {
    return {};
  }
  return EncodableValue(EncodableMap{
      {EncodableValue("frame"), Bounds(info.rcMonitor)},
      {EncodableValue("visibleFrame"), Bounds(info.rcWork)},
      {EncodableValue("scaleFactor"),
       EncodableValue(FlutterDesktopGetDpiForMonitor(monitor) / 96.0)},
  });
}

BOOL CALLBACK CollectScreen(HMONITOR monitor, HDC, LPRECT, LPARAM data) {
  auto screen = Screen(monitor);
  if (!screen.IsNull()) {
    reinterpret_cast<EncodableList*>(data)->push_back(std::move(screen));
  }
  return TRUE;
}

}  // namespace

void WindowSizePluginRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  auto* plugin = flutter::PluginRegistrarManager::GetInstance()
                     ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar);
  flutter::MethodChannel<> channel(plugin->messenger(), "com.blue.rustviewer/screens",
                                   &flutter::StandardMethodCodec::GetInstance());
  channel.SetMethodCallHandler(
      [plugin](const flutter::MethodCall<>& call,
               std::unique_ptr<flutter::MethodResult<>> result) {
        if (call.method_name() == "getScreens") {
          EncodableList screens;
          if (!EnumDisplayMonitors(nullptr, nullptr, CollectScreen,
                                   reinterpret_cast<LPARAM>(&screens))) {
            result->Error("screen-enumeration", "EnumDisplayMonitors failed");
            return;
          }
          result->Success(EncodableValue(std::move(screens)));
        } else if (call.method_name() == "getWindowScreen") {
          auto* view = plugin->GetView();
          const HWND window = view ? GetAncestor(view->GetNativeWindow(), GA_ROOT) : nullptr;
          const HMONITOR monitor = window ? MonitorFromWindow(window, MONITOR_DEFAULTTOPRIMARY) : nullptr;
          result->Success(Screen(monitor));
        } else {
          result->NotImplemented();
        }
      });
}
