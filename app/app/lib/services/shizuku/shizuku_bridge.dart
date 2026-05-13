import 'package:flutter/services.dart';

class ShizukuBridge {
  static const MethodChannel _channel = MethodChannel('zijinghua/shizuku');

  // ── 基础状态 ──

  Future<Map<String, dynamic>> getStatus() async {
    try {
      final result =
          await _channel.invokeMapMethod<String, dynamic>('getStatus');
      return result ?? <String, dynamic>{};
    } on MissingPluginException {
      return <String, dynamic>{};
    }
  }

  Future<bool> isAvailable() async {
    try {
      final result = await _channel.invokeMethod<bool>('isAvailable');
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> checkPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('checkPermission');
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> requestPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestPermission');
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  // ── 设备信息 ──

  Future<Map<String, dynamic>> getDeviceInfo() async {
    try {
      final result =
          await _channel.invokeMapMethod<String, dynamic>('getDeviceInfo');
      return result ?? <String, dynamic>{};
    } on MissingPluginException {
      return <String, dynamic>{};
    }
  }

  Future<Map<String, dynamic>> getBatteryInfo() async {
    try {
      final result =
          await _channel.invokeMapMethod<String, dynamic>('getBatteryInfo');
      return result ?? <String, dynamic>{};
    } on MissingPluginException {
      return <String, dynamic>{};
    }
  }

  Future<Map<String, dynamic>> getNetworkInfo() async {
    try {
      final result =
          await _channel.invokeMapMethod<String, dynamic>('getNetworkInfo');
      return result ?? <String, dynamic>{};
    } on MissingPluginException {
      return <String, dynamic>{};
    }
  }

  Future<Map<String, dynamic>> getStorageInfo() async {
    try {
      final result =
          await _channel.invokeMapMethod<String, dynamic>('getStorageInfo');
      return result ?? <String, dynamic>{};
    } on MissingPluginException {
      return <String, dynamic>{};
    }
  }

  // ── 应用管理 ──

  Future<List<String>> listPackages({bool includeSystem = false}) async {
    try {
      final result = await _channel.invokeMethod<List<dynamic>>(
        'listPackages',
        {'includeSystemApps': includeSystem},
      );
      return result?.cast<String>() ?? [];
    } on MissingPluginException {
      return [];
    }
  }

  Future<Map<String, dynamic>> getPackageInfo(String packageName) async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'getPackageInfo',
        {'packageName': packageName},
      );
      return result ?? <String, dynamic>{};
    } on MissingPluginException {
      return <String, dynamic>{};
    }
  }

  Future<bool> forceStopApp(String packageName) async {
    try {
      final result = await _channel.invokeMethod<bool>('forceStopApp', {
        'packageName': packageName,
      });
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> clearAppData(String packageName) async {
    try {
      final result = await _channel.invokeMethod<bool>('clearAppData', {
        'packageName': packageName,
      });
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> uninstallApp(String packageName) async {
    try {
      final result = await _channel.invokeMethod<bool>('uninstallApp', {
        'packageName': packageName,
      });
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  // ── 系统设置 ──

  Future<String?> getSystemSetting(String key) async {
    try {
      return await _channel.invokeMethod<String>('getSystemSetting', {
        'key': key,
      });
    } on MissingPluginException {
      return null;
    }
  }

  Future<bool> putSystemSetting(String key, String value) async {
    try {
      final result = await _channel.invokeMethod<bool>('putSystemSetting', {
        'key': key,
        'value': value,
      });
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  // ── Shell ──

  Future<String> executeShell(String command) async {
    try {
      final result = await _channel.invokeMethod<String>('executeShell', {
        'command': command,
      });
      return result ?? '';
    } on MissingPluginException {
      return '';
    }
  }

  // ── 剪贴板 ──

  Future<String> getClipboard() async {
    try {
      final result = await _channel.invokeMethod<String>('getClipboard');
      return result ?? '';
    } on MissingPluginException {
      return '';
    }
  }

  Future<bool> setClipboard(String text) async {
    try {
      final result = await _channel.invokeMethod<bool>('setClipboard', {
        'text': text,
      });
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  // ── 通知 ──

  Future<List<Map<String, dynamic>>> getNotifications() async {
    try {
      final result = await _channel.invokeMethod<List<dynamic>>(
        'getNotifications',
        {'limit': 50},
      );
      if (result == null) return [];
      return result.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } on MissingPluginException {
      return [];
    }
  }

  // ── 截屏 ──

  Future<String> captureScreenshot() async {
    try {
      final result =
          await _channel.invokeMethod<String>('captureScreenshot');
      return result ?? '';
    } on MissingPluginException {
      return '';
    }
  }

  // ── 无线控制 ──

  Future<bool> toggleWifi(bool enabled) async {
    try {
      final result = await _channel.invokeMethod<bool>('toggleWifi', {
        'enabled': enabled,
      });
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> toggleBluetooth(bool enabled) async {
    try {
      final result = await _channel.invokeMethod<bool>('toggleBluetooth', {
        'enabled': enabled,
      });
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  // ── 输入模拟（UI自动化）──

  Future<bool> inputTap(int x, int y) async {
    try {
      final result = await _channel.invokeMethod<bool>('inputTap', {
        'x': x,
        'y': y,
      });
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> inputSwipe(
      int x1, int y1, int x2, int y2, int durationMs) async {
    try {
      final result = await _channel.invokeMethod<bool>('inputSwipe', {
        'x1': x1,
        'y1': y1,
        'x2': x2,
        'y2': y2,
        'durationMs': durationMs,
      });
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> inputText(String text) async {
    try {
      final result = await _channel.invokeMethod<bool>('inputText', {
        'text': text,
      });
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> inputKeyEvent(int keyCode) async {
    try {
      final result = await _channel.invokeMethod<bool>('inputKeyEvent', {
        'keyCode': keyCode,
      });
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }
}
