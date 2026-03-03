// ignore: deprecated_member_use
import 'dart:html' as html;

import 'package:flutter_web_plugins/flutter_web_plugins.dart';

import 'platform_device_code_platform_interface.dart';

/// Web 平台实现：使用 localStorage 持久化稳定 ID，通过 FNV-1a 哈希转换为 9 位数字字符串。
class PlatformDeviceCodeWeb extends PlatformDeviceCodePlatform {
  static void registerWith(Registrar registrar) {
    PlatformDeviceCodePlatform.instance = PlatformDeviceCodeWeb();
  }

  static const String _storageKey = 'platform_device_code_seed';

  /// FNV-1a 32-bit 哈希（与 Windows / iOS 实现保持一致）
  static int _fnv1a32(String input) {
    const int fnvPrime = 0x01000193;
    const int fnvOffset = 0x811c9dc5;
    int hash = fnvOffset;
    for (final int codeUnit in input.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * fnvPrime) & 0xFFFFFFFF; // 保持 32 位
    }
    return hash;
  }

  /// 将 32-bit 哈希值转换为 RustDesk 风格的 9 位数字字符串。
  static String _toNineDigits(int hash) {
    // 映射到 [100000000, 999999999]，确保始终为 9 位
    final int id = (hash % 900000000) + 100000000;
    return id.abs().toString();
  }

  /// 获取或生成一个稳定的浏览器种子，存储在 localStorage 中。
  static String _getOrCreateSeed() {
    final html.Storage storage = html.window.localStorage;
    String? seed = storage[_storageKey];
    if (seed == null || seed.isEmpty) {
      // 首次访问：用时间戳 + userAgent 生成种子，并持久化
      final String base =
          '${html.window.navigator.userAgent}_${DateTime.now().microsecondsSinceEpoch}';
      seed = base;
      storage[_storageKey] = seed;
    }
    return seed;
  }

  @override
  Future<String?> getPlatformVersion() async {
    return 'web/${html.window.navigator.appVersion}';
  }

  @override
  Future<String?> getDeviceId() async {
    try {
      final String seed = _getOrCreateSeed();
      final int hash = _fnv1a32(seed);
      return _toNineDigits(hash);
    } catch (_) {
      return null;
    }
  }
}
