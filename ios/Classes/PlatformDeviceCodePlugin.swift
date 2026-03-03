import Flutter
import UIKit

/// 多平台设备 ID 插件（参考 RustDesk 的 ID 获取方式）
///
/// 设备 ID 为 9 位数字，基于 identifierForVendor 哈希生成，与 RustDesk 格式一致。
public class PlatformDeviceCodePlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "platform_device_code", binaryMessenger: registrar.messenger())
    let instance = PlatformDeviceCodePlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformVersion":
      result("iOS " + UIDevice.current.systemVersion)
    case "getDeviceId":
      result(getDeviceId())
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// 生成 RustDesk 风格的 9 位数字设备 ID。
  /// 优先使用 identifierForVendor，不可用时用随机 UUID 哈希。
  private func getDeviceId() -> String {
    let seed: String
    if let id = UIDevice.current.identifierForVendor?.uuidString {
      seed = id
    } else {
      seed = UUID().uuidString
    }
    return hashToNineDigits(seed)
  }

  /// FNV-1a 64 位哈希后取模得到 9 位数字（无外部依赖）
  private func hashToNineDigits(_ input: String) -> String {
    let bytes = [UInt8](input.utf8)
    var hash: UInt64 = 0xcbf29ce484222325
    for b in bytes {
      hash ^= UInt64(b)
      hash = hash &* 0x100000001b3
    }
    var value = Int64(bitPattern: hash)
    if value < 0 { value = -value }
    value %= 1_000_000_000
    return String(format: "%09d", value)
  }

  private func randomNineDigitId() -> String {
    return hashToNineDigits(UUID().uuidString)
  }
}
