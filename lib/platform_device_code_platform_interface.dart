import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'platform_device_code_method_channel.dart';

abstract class PlatformDeviceCodePlatform extends PlatformInterface {
  /// Constructs a PlatformDeviceCodePlatform.
  PlatformDeviceCodePlatform() : super(token: _token);

  static final Object _token = Object();

  static PlatformDeviceCodePlatform _instance = MethodChannelPlatformDeviceCode();

  /// The default instance of [PlatformDeviceCodePlatform] to use.
  ///
  /// Defaults to [MethodChannelPlatformDeviceCode].
  static PlatformDeviceCodePlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [PlatformDeviceCodePlatform] when
  /// they register themselves.
  static set instance(PlatformDeviceCodePlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  /// 获取设备 ID（RustDesk 风格：9 位数字，基于硬件/稳定标识生成）
  Future<String?> getDeviceId() {
    throw UnimplementedError('getDeviceId() has not been implemented.');
  }
}
