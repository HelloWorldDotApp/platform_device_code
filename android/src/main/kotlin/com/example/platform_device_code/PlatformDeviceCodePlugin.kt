package com.example.platform_device_code

import android.content.Context
import android.provider.Settings
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.security.MessageDigest
import java.util.UUID

/**
 * 多平台设备 ID 插件（参考 RustDesk 的 ID 获取方式）
 *
 * 设备 ID 为 9 位数字，基于 ANDROID_ID 哈希生成，与 RustDesk 格式一致。
 */
class PlatformDeviceCodePlugin :
    FlutterPlugin,
    MethodCallHandler {

    private lateinit var channel: MethodChannel
    private var applicationContext: Context? = null

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = flutterPluginBinding.applicationContext
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "platform_device_code")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getPlatformVersion" -> result.success("Android ${android.os.Build.VERSION.RELEASE}")
            "getDeviceId" -> result.success(getDeviceId())
            else -> result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        applicationContext = null
    }

    /**
     * 生成 RustDesk 风格的 9 位数字设备 ID。
     * 优先使用 ANDROID_ID，不可用时用随机 UUID 哈希，保证同一设备稳定、不同设备区分。
     */
    private fun getDeviceId(): String {
        val ctx = applicationContext ?: return randomNineDigitId()
        val seed = try {
            Settings.Secure.getString(ctx.contentResolver, Settings.Secure.ANDROID_ID)
                ?: android.os.Build.SERIAL?.takeIf { it.isNotEmpty() }
                ?: return randomNineDigitId()
        } catch (e: Exception) {
            return randomNineDigitId()
        }
        return hashToNineDigits(seed)
    }

    private fun hashToNineDigits(input: String): String {
        val digest = MessageDigest.getInstance("SHA-256")
        val hash = digest.digest(input.toByteArray(Charsets.UTF_8))
        // 取前 8 字节转为 long 的绝对值，再模 10^9，得到 0..999999999
        var value = 0L
        for (i in 0..7) {
            value = (value shl 8) or (hash[i].toLong() and 0xFF)
        }
        if (value < 0) value = -value
        value %= 1_000_000_000
        return "%09d".format(value)
    }

    private fun randomNineDigitId(): String {
        return hashToNineDigits(UUID.randomUUID().toString())
    }
}
