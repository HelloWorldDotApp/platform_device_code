#ifndef FLUTTER_PLUGIN_PLATFORM_DEVICE_CODE_PLUGIN_H_
#define FLUTTER_PLUGIN_PLATFORM_DEVICE_CODE_PLUGIN_H_

#include <flutter_plugin_registrar.h>
#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>

#include <memory>

#ifndef FLUTTER_PLUGIN_EXPORT
#ifdef FLUTTER_PLUGIN_IMPL
#define FLUTTER_PLUGIN_EXPORT __declspec(dllexport)
#else
#define FLUTTER_PLUGIN_EXPORT __declspec(dllimport)
#endif
#endif

#if defined(__cplusplus)
extern "C" {
#endif

FLUTTER_PLUGIN_EXPORT void PlatformDeviceCodePluginRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar);

#if defined(__cplusplus)
}  // extern "C"
#endif

namespace platform_device_code {

class PlatformDeviceCodePlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar);

  PlatformDeviceCodePlugin();

  virtual ~PlatformDeviceCodePlugin();

  // Disallow copy and assign.
  PlatformDeviceCodePlugin(const PlatformDeviceCodePlugin&) = delete;
  PlatformDeviceCodePlugin& operator=(const PlatformDeviceCodePlugin&) = delete;

  // Called when a method is called on this plugin's channel from Dart.
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue> &method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
};

}  // namespace platform_device_code

#endif  // FLUTTER_PLUGIN_PLATFORM_DEVICE_CODE_PLUGIN_H_
