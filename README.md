# platform_device_code

多平台获取设备 ID 的 Flutter 插件，设备 ID 的生成方式参考 [RustDesk](https://github.com/rustdesk/rustdesk) 的 ID 获取逻辑。

## 设备 ID 说明

- **格式**：9 位数字字符串（如 `"123456789"`）。
- **生成方式**：
  - **Android**：基于 `Settings.Secure.ANDROID_ID` 做 SHA-256 哈希后取模得到 9 位数字；不可用时使用随机 UUID 哈希。
  - **iOS**：基于 `UIDevice.identifierForVendor` 做 FNV-1a 哈希后取模得到 9 位数字；不可用时使用随机 UUID 哈希。
- **稳定性**：同一设备在同一平台下多次调用返回相同 ID；适用于远程桌面、设备绑定等场景。
- **Windows**：基于首个非回环网卡的 MAC 地址做 FNV-1a 哈希得到 9 位数字；无网卡时使用随机种子。
- **Web**：基于 `userAgent + 时间戳微秒` 生成唯一种子，保存到 `localStorage`（key: `platform_device_code_seed`）；依赖 `localStorage`，无痕模式或用户清除浏览器数据后 ID 会重新生成。

## 支持平台

- Android
- iOS
- Windows
- Web

## 使用方式

当前 Git 版本要求 Flutter 3.44 和 Dart 3.12 及以上。Android 插件沿用应用的 Kotlin 配置，
Java 与 Kotlin 均以 JVM 17 为目标。示例使用 AGP 9 的内置 Kotlin，需 Flutter 3.47 及以上。
在 `example` 目录连接 Android 设备后，可运行 `flutter test integration_test/plugin_integration_test.dart` 验证版本和九位设备码。

```yaml
dependencies:
  platform_device_code: ^0.0.2
```

```dart
import 'package:platform_device_code/platform_device_code.dart';

final plugin = PlatformDeviceCode();

// 获取 9 位设备 ID
String? deviceId = await plugin.getDeviceId();
// 例如: "123456789"
```

## Getting Started

本插件基于 [Flutter 插件开发](https://docs.flutter.dev/to/develop-plugins) 规范，包含 Android、iOS、Windows 与 Web 平台实现。运行示例请进入 `example` 目录执行 `flutter run`（可选设备如 `-d windows`、`-d chrome`）。
