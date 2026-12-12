import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:platform_device_code/platform_device_code.dart';

/// 在应用进程中验证原生插件注册和设备码通道。
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('原生插件返回平台版本和九位设备码', (tester) async {
    final PlatformDeviceCode plugin = PlatformDeviceCode();
    final String? version = await plugin.getPlatformVersion();
    expect(version?.isNotEmpty, true);
    expect(await plugin.getDeviceId(), matches(RegExp(r'^[0-9]{9}$')));
  });
}
