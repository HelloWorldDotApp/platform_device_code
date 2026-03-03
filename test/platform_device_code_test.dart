import 'package:flutter_test/flutter_test.dart';
import 'package:platform_device_code/platform_device_code.dart';
import 'package:platform_device_code/platform_device_code_platform_interface.dart';
import 'package:platform_device_code/platform_device_code_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockPlatformDeviceCodePlatform
    with MockPlatformInterfaceMixin
    implements PlatformDeviceCodePlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  @override
  Future<String?> getDeviceId() => Future.value('123456789');
}

void main() {
  final PlatformDeviceCodePlatform initialPlatform = PlatformDeviceCodePlatform.instance;

  test('$MethodChannelPlatformDeviceCode is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelPlatformDeviceCode>());
  });

  test('getPlatformVersion', () async {
    PlatformDeviceCode platformDeviceCodePlugin = PlatformDeviceCode();
    MockPlatformDeviceCodePlatform fakePlatform = MockPlatformDeviceCodePlatform();
    PlatformDeviceCodePlatform.instance = fakePlatform;

    expect(await platformDeviceCodePlugin.getPlatformVersion(), '42');
  });

  test('getDeviceId', () async {
    PlatformDeviceCode platformDeviceCodePlugin = PlatformDeviceCode();
    MockPlatformDeviceCodePlatform fakePlatform = MockPlatformDeviceCodePlatform();
    PlatformDeviceCodePlatform.instance = fakePlatform;
    expect(await platformDeviceCodePlugin.getDeviceId(), '123456789');
  });
}
