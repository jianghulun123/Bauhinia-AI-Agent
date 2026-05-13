package com.example.zijinghua

import android.app.ActivityManager
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.wifi.WifiManager
import android.os.BatteryManager
import android.os.Build
import android.os.Environment
import android.os.StatFs
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import rikka.shizuku.Shizuku
import java.io.BufferedReader
import java.io.File
import java.io.InputStreamReader
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class MainActivity : FlutterActivity() {

    private var binderAvailable = false
    private var pendingPermissionResult: MethodChannel.Result? = null

    // ── Shizuku 监听器 ──

    private val binderReceivedListener = Shizuku.OnBinderReceivedListener {
        binderAvailable = true
    }

    private val binderDeadListener = Shizuku.OnBinderDeadListener {
        binderAvailable = false
    }

    private val permissionResultListener =
        Shizuku.OnRequestPermissionResultListener { _, grantResult ->
            if (grantResult == PackageManager.PERMISSION_GRANTED) {
                pendingPermissionResult?.success(true)
                pendingPermissionResult = null
            }
        }

    // ── Flutter Engine 初始化 ──

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        registerShizukuListeners()
        registerShizukuChannel(flutterEngine)
    }

    override fun onDestroy() {
        pendingPermissionResult = null
        unregisterShizukuListeners()
        super.onDestroy()
    }

    // ── Shizuku Channel ──

    private fun registerShizukuChannel(flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SHIZUKU_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                // 基础状态
                "getStatus" -> result.success(getShizukuStatus())
                "isAvailable" -> result.success(isShizukuAvailable())
                "checkPermission" -> result.success(hasShizukuPermission())
                "requestPermission" -> requestShizukuPermission(result)

                // 设备信息
                "getDeviceInfo" -> result.success(getDeviceInfo())
                "getBatteryInfo" -> result.success(getBatteryInfo())
                "getNetworkInfo" -> result.success(getNetworkInfo())
                "getStorageInfo" -> result.success(getStorageInfo())

                // 应用管理
                "listPackages" -> {
                    val includeSystem = call.argument<Boolean>("includeSystemApps") ?: false
                    result.success(listPackages(includeSystem))
                }
                "getPackageInfo" -> {
                    val pkg = call.argument<String>("packageName") ?: ""
                    result.success(getPackageInfo(pkg))
                }
                "forceStopApp" -> result.success(forceStopApp(call.argument("packageName")))
                "clearAppData" -> result.success(clearAppData(call.argument("packageName")))
                "uninstallApp" -> result.success(uninstallApp(call.argument("packageName")))

                // 系统设置
                "getSystemSetting" -> {
                    val key = call.argument<String>("key") ?: ""
                    result.success(getSystemSetting(key))
                }
                "putSystemSetting" -> {
                    val key = call.argument<String>("key") ?: ""
                    val value = call.argument<String>("value") ?: ""
                    result.success(putSystemSetting(key, value))
                }

                // Shell
                "executeShell" -> {
                    val cmd = call.argument<String>("command") ?: ""
                    result.success(executeShell(cmd))
                }

                // 剪贴板
                "getClipboard" -> result.success(getClipboard())
                "setClipboard" -> {
                    val text = call.argument<String>("text") ?: ""
                    result.success(setClipboard(text))
                }

                // 通知
                "getNotifications" -> result.success(getNotifications())

                // 截屏
                "captureScreenshot" -> result.success(captureScreenshot())

                // 无线控制
                "toggleWifi" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    result.success(toggleWifi(enabled))
                }
                "toggleBluetooth" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    result.success(toggleBluetooth(enabled))
                }

                // 输入模拟
                "inputTap" -> {
                    val x = call.argument<Int>("x") ?: 0
                    val y = call.argument<Int>("y") ?: 0
                    result.success(inputTap(x, y))
                }
                "inputSwipe" -> {
                    result.success(
                        inputSwipe(
                            call.argument("x1") ?: 0,
                            call.argument("y1") ?: 0,
                            call.argument("x2") ?: 0,
                            call.argument("y2") ?: 0,
                            call.argument("durationMs") ?: 300,
                        )
                    )
                }
                "inputText" -> {
                    val text = call.argument<String>("text") ?: ""
                    result.success(inputText(text))
                }
                "inputKeyEvent" -> {
                    val keyCode = call.argument<Int>("keyCode") ?: 0
                    result.success(inputKeyEvent(keyCode))
                }

                else -> result.notImplemented()
            }
        }
    }

    // ────────── Shizuku 生命周期 ──────────

    private fun registerShizukuListeners() {
        runCatching {
            Shizuku.addBinderReceivedListener(binderReceivedListener)
            Shizuku.addBinderDeadListener(binderDeadListener)
            Shizuku.addRequestPermissionResultListener(permissionResultListener)
            binderAvailable = Shizuku.pingBinder()
        }.onFailure {
            binderAvailable = false
        }
    }

    private fun unregisterShizukuListeners() {
        runCatching {
            Shizuku.removeBinderReceivedListener(binderReceivedListener)
            Shizuku.removeBinderDeadListener(binderDeadListener)
            Shizuku.removeRequestPermissionResultListener(permissionResultListener)
        }
    }

    private fun isShizukuAvailable(): Boolean {
        return runCatching {
            binderAvailable = Shizuku.pingBinder()
            binderAvailable
        }.getOrDefault(false)
    }

    private fun hasShizukuPermission(): Boolean {
        if (!isShizukuAvailable()) return false
        return runCatching {
            Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED
        }.getOrDefault(false)
    }

    private fun requestShizukuPermission(result: MethodChannel.Result) {
        if (!isShizukuAvailable()) { result.success(false); return }
        if (hasShizukuPermission()) { result.success(true); return }
        if (pendingPermissionResult != null) { result.success(false); return }
        pendingPermissionResult = result
        runCatching {
            Shizuku.requestPermission(0)
        }.onFailure {
            pendingPermissionResult = null
            result.success(false)
        }
    }

    private fun getShizukuStatus(): Map<String, Any> {
        val available = isShizukuAvailable()
        val authorized = hasShizukuPermission()
        val uid = if (available) runCatching { Shizuku.getUid() }.getOrDefault(-1) else -1
        val mode = when (uid) {
            0 -> "root"
            2000 -> "shell"
            -1 -> "unknown"
            else -> "uid:$uid"
        }
        val version =
            if (available) runCatching { Shizuku.getVersion().toString() }.getOrDefault("") else ""
        val message = when {
            !available -> "Shizuku 未启动或 Binder 不可用"
            !authorized -> "Shizuku 未授权"
            else -> "Shizuku 已连接"
        }
        return mapOf(
            "available" to available,
            "authorized" to authorized,
            "uid" to uid,
            "mode" to mode,
            "version" to version,
            "message" to message,
        )
    }

    // ────────── 设备信息 ──────────

    private fun getDeviceInfo(): Map<String, Any> {
        return mapOf(
            "manufacturer" to Build.MANUFACTURER,
            "model" to Build.MODEL,
            "brand" to Build.BRAND,
            "device" to Build.DEVICE,
            "product" to Build.PRODUCT,
            "sdkVersion" to Build.VERSION.SDK_INT,
            "osVersion" to Build.VERSION.RELEASE,
            "cpuAbi" to Build.SUPPORTED_ABIS.joinToString(", "),
            "totalMemoryMB" to (getTotalMemory() / (1024 * 1024)),
            "screenWidth" to resources.displayMetrics.widthPixels,
            "screenHeight" to resources.displayMetrics.heightPixels,
            "density" to resources.displayMetrics.density,
        )
    }

    private fun getBatteryInfo(): Map<String, Any> {
        val batteryIntent =
            registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        if (batteryIntent == null) return emptyMap()
        val level = batteryIntent.getIntExtra(BatteryManager.EXTRA_LEVEL, -1)
        val scale = batteryIntent.getIntExtra(BatteryManager.EXTRA_SCALE, 100)
        val pct = if (scale > 0) (level * 100f / scale).toInt() else -1
        val status = when (batteryIntent.getIntExtra(BatteryManager.EXTRA_STATUS, -1)) {
            BatteryManager.BATTERY_STATUS_CHARGING -> "charging"
            BatteryManager.BATTERY_STATUS_DISCHARGING -> "discharging"
            BatteryManager.BATTERY_STATUS_FULL -> "full"
            BatteryManager.BATTERY_STATUS_NOT_CHARGING -> "not_charging"
            else -> "unknown"
        }
        val temp = batteryIntent.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, -1)
        return mapOf(
            "level" to pct,
            "status" to status,
            "temperature" to (if (temp > 0) temp / 10f else -1f),
            "health" to batteryIntent.getIntExtra(BatteryManager.EXTRA_HEALTH, 1),
            "isCharging" to (status == "charging"),
        )
    }

    private fun getNetworkInfo(): Map<String, Any> {
        val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager
        val caps = cm?.getNetworkCapabilities(cm.activeNetwork)
        val wifiManager = applicationContext.getSystemService(Context.WIFI_SERVICE) as? WifiManager
        val wifiInfo = wifiManager?.connectionInfo

        val type = when {
            caps?.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) == true -> "wifi"
            caps?.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) == true -> "cellular"
            caps?.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) == true -> "ethernet"
            else -> "none"
        }
        return mapOf(
            "connected" to (type != "none"),
            "type" to type,
            "wifiSsid" to (wifiInfo?.ssid?.trim('"') ?: ""),
            "wifiSignalLevel" to (wifiInfo?.rssi ?: 0),
            "ipAddress" to ipAddressToString(wifiInfo?.ipAddress ?: 0),
        )
    }

    private fun getStorageInfo(): Map<String, Any> {
        val data = StatFs(Environment.getDataDirectory().path)
        return mapOf(
            "internalTotalMB" to (data.blockSizeLong * data.blockCountLong / (1024 * 1024)),
            "internalAvailableMB" to (data.blockSizeLong * data.availableBlocksLong / (1024 * 1024)),
        )
    }

    private fun ipAddressToString(ip: Int): String {
        return "${ip and 0xFF}.${(ip shr 8) and 0xFF}.${(ip shr 16) and 0xFF}.${(ip shr 24) and 0xFF}"
    }

    private fun getTotalMemory(): Long {
        val am = getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager ?: return 0
        val memInfo = ActivityManager.MemoryInfo()
        am.getMemoryInfo(memInfo)
        return memInfo.totalMem
    }

    // ────────── 应用管理 ──────────

    private fun listPackages(includeSystemApps: Boolean): List<String> {
        return packageManager.getInstalledPackages(0)
            .asSequence()
            .filter { pkg ->
                val appInfo = pkg.applicationInfo
                includeSystemApps || appInfo == null ||
                        (appInfo.flags and ApplicationInfo.FLAG_SYSTEM) == 0
            }
            .map { it.packageName }
            .sorted()
            .toList()
    }

    private fun getPackageInfo(pkgName: String): Map<String, Any> {
        if (!isShizukuAvailable() || !hasShizukuPermission()) return emptyMap()
        return runCatching {
            val info = packageManager.getPackageInfo(pkgName, PackageManager.GET_PERMISSIONS)
            val appInfo = info.applicationInfo ?: return emptyMap()
            mapOf(
                "packageName" to info.packageName,
                "versionName" to (info.versionName ?: ""),
                "versionCode" to (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) info.longVersionCode else info.versionCode.toLong()),
                "appName" to (packageManager.getApplicationLabel(appInfo).toString()),
                "firstInstallTime" to info.firstInstallTime,
                "lastUpdateTime" to info.lastUpdateTime,
                "isSystemApp" to ((appInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0),
                "permissions" to (info.requestedPermissions?.toList() ?: emptyList<String>()),
            )
        }.getOrDefault(emptyMap())
    }

    private fun forceStopApp(pkgName: String?): Boolean {
        if (pkgName.isNullOrEmpty() || !isShizukuAvailable() || !hasShizukuPermission()) return false
        return runShell("am force-stop $pkgName")
    }

    private fun clearAppData(pkgName: String?): Boolean {
        if (pkgName.isNullOrEmpty() || !isShizukuAvailable() || !hasShizukuPermission()) return false
        return runShell("pm clear $pkgName")
    }

    private fun uninstallApp(pkgName: String?): Boolean {
        if (pkgName.isNullOrEmpty() || !isShizukuAvailable() || !hasShizukuPermission()) return false
        return runShell("pm uninstall $pkgName")
    }

    // ────────── 系统设置 ──────────

    private fun getSystemSetting(key: String): String? {
        if (!isShizukuAvailable() || !hasShizukuPermission()) return null
        if (!key.matches(SETTING_KEY_REGEX)) return null
        return runCatching {
            Settings.System.getString(contentResolver, key)
                ?: Settings.Global.getString(contentResolver, key)
                ?: Settings.Secure.getString(contentResolver, key)
        }.getOrNull()
    }

    private fun putSystemSetting(key: String, value: String): Boolean {
        if (!isShizukuAvailable() || !hasShizukuPermission()) return false
        if (!key.matches(SETTING_KEY_REGEX)) return false
        return runCatching {
            Settings.System.putString(contentResolver, key, value)
            true
        }.getOrDefault(false)
    }

    // ────────── Shell ──────────

    private fun executeShell(command: String): String {
        if (!isShizukuAvailable() || !hasShizukuPermission()) return ""
        return runShellOutput(command).trim()
    }

    private fun runShell(cmd: String): Boolean {
        return runCatching {
            val process = Runtime.getRuntime().exec(arrayOf("sh", "-c", cmd))
            process.waitFor()
            process.exitValue() == 0
        }.getOrDefault(false)
    }

    private fun runShellOutput(cmd: String): String {
        return runCatching {
            val process = Runtime.getRuntime().exec(arrayOf("sh", "-c", cmd))
            val reader = BufferedReader(InputStreamReader(process.inputStream))
            val sb = StringBuilder()
            var line: String?
            while (reader.readLine().also { line = it } != null) {
                sb.appendLine(line)
            }
            process.waitFor()
            sb.toString()
        }.getOrDefault("")
    }

    // ────────── 剪贴板 ──────────

    private fun getClipboard(): String {
        return runCatching {
            val cm = getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager ?: return ""
            cm.primaryClip?.getItemAt(0)?.text?.toString() ?: ""
        }.getOrDefault("")
    }

    private fun setClipboard(text: String): Boolean {
        return runCatching {
            val cm = getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager ?: return false
            val clip = android.content.ClipData.newPlainText("zijinghua", text)
            cm.setPrimaryClip(clip)
            true
        }.getOrDefault(false)
    }

    // ────────── 通知 ──────────

    private fun getNotifications(): List<Map<String, Any>> {
        if (!isShizukuAvailable() || !hasShizukuPermission()) return emptyList()
        // 使用 dumpsys notification 获取活跃通知
        val output = runShellOutput("dumpsys notification --noredact | grep 'pkg=' | head -50")
        if (output.isBlank()) return emptyList()
        val result = mutableListOf<Map<String, Any>>()
        val lines = output.lines()
        var i = 0
        while (i < lines.size) {
            val line = lines[i].trim()
            if (line.startsWith("pkg=")) {
                val pkg = line.removePrefix("pkg=").trim()
                i++
                val title = if (i < lines.size) {
                    val t = lines[i].trim()
                    if (t.startsWith("android.title=")) t.removePrefix("android.title=").trim()
                    else ""
                } else ""
                i++
                val text = if (i < lines.size) {
                    val t = lines[i].trim()
                    if (t.startsWith("android.text=")) t.removePrefix("android.text=").trim()
                    else ""
                } else ""
                result.add(mapOf("packageName" to pkg, "title" to title, "text" to text))
            }
            i++
        }
        if (result.isEmpty() && output.isNotBlank()) {
            // 降级: 返回原始输出作为粗略结果
            return output.lines().take(20).map { mapOf("raw" to it) }
        }
        return result
    }

    // ────────── 截屏 ──────────

    private fun captureScreenshot(): String {
        if (!isShizukuAvailable() || !hasShizukuPermission()) return ""
        val timestamp = SimpleDateFormat("yyyyMMdd_HHmmss", Locale.getDefault()).format(Date())
        val path = "${Environment.getExternalStorageDirectory()?.path ?: cacheDir.absolutePath}/Pictures/zijinghua_screenshot_$timestamp.png"
        return runCatching {
            val parent = File(path).parentFile
            if (parent != null && !parent.exists()) parent.mkdirs()
            val ok = runShell("screencap -p $path")
            if (ok && File(path).exists()) path else ""
        }.getOrDefault("")
    }

    // ────────── 无线控制 ──────────

    private fun toggleWifi(enabled: Boolean): Boolean {
        if (!isShizukuAvailable() || !hasShizukuPermission()) return false
        return if (enabled) runShell("svc wifi enable") else runShell("svc wifi disable")
    }

    private fun toggleBluetooth(enabled: Boolean): Boolean {
        if (!isShizukuAvailable() || !hasShizukuPermission()) return false
        return if (enabled) runShell("svc bluetooth enable") else runShell("svc bluetooth disable")
    }

    // ────────── 输入模拟 ──────────

    private fun inputTap(x: Int, y: Int): Boolean {
        if (!isShizukuAvailable() || !hasShizukuPermission()) return false
        return runShell("input tap $x $y")
    }

    private fun inputSwipe(
        x1: Int, y1: Int, x2: Int, y2: Int, durationMs: Int
    ): Boolean {
        if (!isShizukuAvailable() || !hasShizukuPermission()) return false
        return runShell("input swipe $x1 $y1 $x2 $y2 $durationMs")
    }

    private fun inputText(text: String): Boolean {
        if (!isShizukuAvailable() || !hasShizukuPermission()) return false
        val escaped = text.replace("'", "'\\''")
        return runShell("input text '$escaped'")
    }

    private fun inputKeyEvent(keyCode: Int): Boolean {
        if (!isShizukuAvailable() || !hasShizukuPermission()) return false
        return runShell("input keyevent $keyCode")
    }

    companion object {
        private const val SHIZUKU_CHANNEL = "zijinghua/shizuku"

        private val SETTING_KEY_REGEX = Regex("^[A-Za-z0-9_.-]{1,80}$")
    }
}
