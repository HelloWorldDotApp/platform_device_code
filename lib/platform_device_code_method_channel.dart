import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'platform_device_code_platform_interface.dart';

/// An implementation of [PlatformDeviceCodePlatform] that uses method channels.
class MethodChannelPlatformDeviceCode extends PlatformDeviceCodePlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('platform_device_code');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }

  @override
  Future<String?> getDeviceId() async {
    final id = await methodChannel.invokeMethod<String>('getDeviceId');
    return id;
  }
}
