# platform_device_code

多平台获取设备 ID 的 Flutter 插件，设备 ID 的生成方式参考 [RustDesk](https://github.com/rustdesk/rustdesk) 的 ID 获取逻辑。

## 设备 ID 说明

- **格式**：9 位数字字符串（如 `"123456789"`），与 RustDesk 的 `--get-id` 输出格式一致。
- **生成方式**：
  - **Android**：基于 `Settings.Secure.ANDROID_ID` 做 SHA-256 哈希后取模得到 9 位数字；不可用时使用随机 UUID 哈希。
  - **iOS**：基于 `UIDevice.identifierForVendor` 做 FNV-1a 哈希后取模得到 9 位数字；不可用时使用随机 UUID 哈希。
- **稳定性**：同一设备在同一平台下多次调用返回相同 ID；适用于远程桌面、设备绑定等场景。
- **Windows**：基于首个非回环网卡的 MAC 地址做 FNV-1a 哈希得到 9 位数字；无网卡时使用随机种子。

## 支持平台

- Android
- iOS
- Windows（已实现 `getDeviceId`；若构建时出现 LNK2019 链接错误，可尝试 `flutter clean && flutter pub get` 后重新 `flutter build windows`，或先在 Android/iOS 上验证。）

## 使用方式

```yaml
dependencies:
  platform_device_code: ^0.0.1
```

```dart
import 'package:platform_device_code/platform_device_code.dart';

final plugin = PlatformDeviceCode();

// 获取 9 位设备 ID（RustDesk 风格）
String? deviceId = await plugin.getDeviceId();
// 例如: "123456789"
```

## Getting Started

本插件基于 [Flutter 插件开发](https://docs.flutter.dev/to/develop-plugins) 规范，包含 Android、iOS 与 Windows 平台实现。运行示例请进入 `example` 目录执行 `flutter run`（可选设备如 `-d windows`、`-d chrome`）。
