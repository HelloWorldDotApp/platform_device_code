// Windows 头文件顺序：winsock2 必须在最前，否则与 windows.h 中的 winsock 冲突
#include <winsock2.h>
#include <ws2tcpip.h>

#include "platform_device_code_plugin.h"

#include <windows.h>
#include <VersionHelpers.h>
#include <iphlpapi.h>

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <flutter/standard_method_codec.h>

#include <memory>
#include <random>
#include <sstream>
#include <string>
#include <vector>

#pragma comment(lib, "iphlpapi.lib")

namespace platform_device_code {

namespace {

// FNV-1a 64 位哈希，将种子字符串转为 0..999999999 的 9 位数字
std::string HashToNineDigits(const std::string& seed) {
  static const uint64_t kFnvPrime = 0x100000001b3ULL;
  static const uint64_t kFnvOffset = 0xcbf29ce484222325ULL;
  uint64_t hash = kFnvOffset;
  for (unsigned char c : seed) {
    hash ^= c;
    hash *= kFnvPrime;
  }
  int64_t value = static_cast<int64_t>(hash);
  if (value < 0) value = -value;
  value %= 1000000000;
  char buf[16];
  snprintf(buf, sizeof(buf), "%09lld", static_cast<long long>(value));
  return std::string(buf);
}

// 获取第一个非回环、有物理地址的网卡 MAC，组成字符串作为种子
std::string GetMacSeed() {
  ULONG buf_len = 0;
  if (GetAdaptersAddresses(AF_UNSPEC,
                          GAA_FLAG_INCLUDE_PREFIX | GAA_FLAG_SKIP_ANYCAST |
                              GAA_FLAG_SKIP_MULTICAST | GAA_FLAG_SKIP_DNS_SERVER,
                          nullptr, nullptr, &buf_len) != ERROR_BUFFER_OVERFLOW) {
    return "";
  }
  std::vector<BYTE> buf(buf_len);
  PIP_ADAPTER_ADDRESSES adapters =
      reinterpret_cast<PIP_ADAPTER_ADDRESSES>(buf.data());
  if (GetAdaptersAddresses(AF_UNSPEC,
                           GAA_FLAG_INCLUDE_PREFIX | GAA_FLAG_SKIP_ANYCAST |
                               GAA_FLAG_SKIP_MULTICAST | GAA_FLAG_SKIP_DNS_SERVER,
                           nullptr, adapters, &buf_len) != NO_ERROR) {
    return "";
  }
  for (PIP_ADAPTER_ADDRESSES cur = adapters; cur != nullptr; cur = cur->Next) {
    if (cur->IfType == IF_TYPE_SOFTWARE_LOOPBACK) continue;
    if (cur->PhysicalAddressLength == 0) continue;
    std::ostringstream oss;
    for (DWORD i = 0; i < cur->PhysicalAddressLength; ++i) {
      oss << std::hex << static_cast<int>(cur->PhysicalAddress[i]);
    }
    return oss.str();
  }
  return "";
}

std::string GetDeviceIdImpl() {
  std::string seed = GetMacSeed();
  if (seed.empty()) {
    std::random_device rd;
    std::mt19937_64 gen(rd());
    seed = std::to_string(gen());
  }
  return HashToNineDigits(seed);
}

}  // namespace

// static
void PlatformDeviceCodePlugin::RegisterWithRegistrar(
    flutter::PluginRegistrarWindows* registrar) {
  auto channel =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          registrar->messenger(), "platform_device_code",
          &flutter::StandardMethodCodec::GetInstance());

  auto plugin = std::make_unique<PlatformDeviceCodePlugin>();

  channel->SetMethodCallHandler(
      [plugin_pointer = plugin.get()](const auto& call, auto result) {
        plugin_pointer->HandleMethodCall(call, std::move(result));
      });

  registrar->AddPlugin(std::move(plugin));
}

PlatformDeviceCodePlugin::PlatformDeviceCodePlugin() {}

PlatformDeviceCodePlugin::~PlatformDeviceCodePlugin() {}

void PlatformDeviceCodePlugin::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue>& method_call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  if (method_call.method_name().compare("getPlatformVersion") == 0) {
    std::ostringstream version_stream;
    version_stream << "Windows ";
    if (IsWindows10OrGreater()) {
      version_stream << "10+";
    } else if (IsWindows8OrGreater()) {
      version_stream << "8";
    } else if (IsWindows7OrGreater()) {
      version_stream << "7";
    }
    result->Success(flutter::EncodableValue(version_stream.str()));
  } else if (method_call.method_name().compare("getDeviceId") == 0) {
    result->Success(flutter::EncodableValue(GetDeviceIdImpl()));
  } else {
    result->NotImplemented();
  }
}

}  // namespace platform_device_code
