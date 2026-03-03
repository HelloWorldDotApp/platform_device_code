import 'platform_device_code_platform_interface.dart';

/// 多平台设备 ID 插件（参考 [RustDesk](https://github.com/rustdesk/rustdesk) 的 ID 获取方式）
///
/// 设备 ID 为 9 位数字字符串，基于各平台稳定标识（Android: ANDROID_ID，iOS: identifierForVendor）
/// 生成，与 RustDesk 的 ID 格式一致。
class PlatformDeviceCode {
  Future<String?> getPlatformVersion() {
    return PlatformDeviceCodePlatform.instance.getPlatformVersion();
  }

  /// 获取当前设备的 9 位数字 ID（RustDesk 风格）
  ///
  /// 返回值如 "123456789"，可用于远程桌面等场景的设备标识。
  Future<String?> getDeviceId() {
    return PlatformDeviceCodePlatform.instance.getDeviceId();
  }
}
