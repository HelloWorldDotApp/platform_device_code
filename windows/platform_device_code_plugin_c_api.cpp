#include "include/platform_device_code/platform_device_code_plugin_c_api.h"

#include <flutter/plugin_registrar_windows.h>

#include "platform_device_code_plugin.h"

void PlatformDeviceCodePluginRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  platform_device_code::PlatformDeviceCodePlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}
