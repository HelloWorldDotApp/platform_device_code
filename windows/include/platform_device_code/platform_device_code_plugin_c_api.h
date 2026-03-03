#ifndef FLUTTER_PLUGIN_PLATFORM_DEVICE_CODE_PLUGIN_C_API_H_
#define FLUTTER_PLUGIN_PLATFORM_DEVICE_CODE_PLUGIN_C_API_H_

#include <flutter_plugin_registrar.h>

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

#endif  // FLUTTER_PLUGIN_PLATFORM_DEVICE_CODE_PLUGIN_C_API_H_
