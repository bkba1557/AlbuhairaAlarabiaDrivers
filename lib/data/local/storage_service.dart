// lib/data/local/storage_service.dart

// ignore_for_file: unnecessary_null_comparison

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ✅ تخزين بيانات المستخدم
  Future<void> saveUserData(Map<String, dynamic> userData) async {
    await _prefs.setString('user_data', jsonEncode(userData));
  }

  Future<Map<String, dynamic>?> getUserData() async {
    final userData = _prefs.getString('user_data');
    if (userData != null) {
      try {
        return jsonDecode(userData);
      } catch (e) {
        print('خطأ في تحليل بيانات المستخدم: $e');
        return null;
      }
    }
    return null;
  }

  Future<void> removeUserData() async {
    await _prefs.remove('user_data');
  }

  // ✅ تخزين التوكن
  Future<void> saveToken(String token) async {
    await _prefs.setString('auth_token', token);
  }

  

  String? getToken() {
    return _prefs.getString('auth_token');
  }

  Future<void> removeToken() async {
    await _prefs.remove('auth_token');
  }

  // ✅ تخزين بيانات السائق
  Future<void> saveDriverData(Map<String, dynamic> driverData) async {
    await _prefs.setString('driver_data', jsonEncode(driverData));
  }

  Future<Map<String, dynamic>?> getDriverData() async {
    final driverData = _prefs.getString('driver_data');
    if (driverData != null) {
      try {
        return jsonDecode(driverData);
      } catch (e) {
        print('خطأ في تحليل بيانات السائق: $e');
        return null;
      }
    }
    return null;
  }

  // ✅ تخزين إعدادات السائق
  Future<void> saveDriverSettings(Map<String, dynamic> settings) async {
    await _prefs.setString('driver_settings', jsonEncode(settings));
  }

  Future<Map<String, dynamic>?> getDriverSettings() async {
    final settings = _prefs.getString('driver_settings');
    if (settings != null) {
      try {
        return jsonDecode(settings);
      } catch (e) {
        print('خطأ في تحليل إعدادات السائق: $e');
        return null;
      }
    }
    return null;
  }

  // ✅ تخزين الإشعارات بشكل عام (بدون الاعتماد على نموذج محدد)
  Future<void> saveNotifications(List<Map<String, dynamic>> notifications) async {
    try {
      final notificationsJson = notifications.map((n) => jsonEncode(n)).toList();
      await _prefs.setStringList('notifications', notificationsJson);
    } catch (e) {
      print('خطأ في حفظ الإشعارات: $e');
    }
  }

  Future<void> saveTokens(String authToken, String refreshToken) async {
  await _prefs.setString('auth_token', authToken);
  await _prefs.setString('refresh_token', refreshToken);
}

String? getRefreshToken() {
  return _prefs.getString('refresh_token');
}

Future<void> removeRefreshToken() async {
  await _prefs.remove('refresh_token');
}


  Future<List<Map<String, dynamic>>> getNotifications() async {
    final notificationsJson = _prefs.getStringList('notifications') ?? [];
    final notifications = <Map<String, dynamic>>[];
    
    for (final json in notificationsJson) {
      try {
        final data = jsonDecode(json);
        notifications.add(Map<String, dynamic>.from(data));
      } catch (e) {
        print('خطأ في تحليل الإشعار: $e');
      }
    }
    
    return notifications;
  }

  // ✅ تخزين بيانات الجلسة
  Future<void> saveSessionData(Map<String, dynamic> sessionData) async {
    await _prefs.setString('session_data', jsonEncode(sessionData));
  }

  Future<Map<String, dynamic>?> getSessionData() async {
    final sessionData = _prefs.getString('session_data');
    if (sessionData != null) {
      try {
        return jsonDecode(sessionData);
      } catch (e) {
        print('خطأ في تحليل بيانات الجلسة: $e');
        return null;
      }
    }
    return null;
  }

  // ✅ تخزين بيانات التطبيق
  Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  Future<String?> getString(String key) async {
    return _prefs.getString(key);
  }

  Future<void> setBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  Future<bool> getBool(String key, {bool defaultValue = false}) async {
    return _prefs.getBool(key) ?? defaultValue;
  }

  Future<void> setInt(String key, int value) async {
    await _prefs.setInt(key, value);
  }

  Future<int> getInt(String key, {int defaultValue = 0}) async {
    return _prefs.getInt(key) ?? defaultValue;
  }

  Future<void> setDouble(String key, double value) async {
    await _prefs.setDouble(key, value);
  }

  Future<double> getDouble(String key, {double defaultValue = 0.0}) async {
    return _prefs.getDouble(key) ?? defaultValue;
  }

  Future<void> setStringList(String key, List<String> value) async {
    await _prefs.setStringList(key, value);
  }

  Future<List<String>> getStringList(String key) async {
    return _prefs.getStringList(key) ?? [];
  }

  // ✅ التحقق من وجود مفتاح
  bool containsKey(String key) {
    return _prefs.containsKey(key);
  }

  // ✅ إزالة مفتاح محدد
  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  // ✅ تنظيف جميع البيانات
  Future<void> clearAllData() async {
    await _prefs.clear();
  }

  // ✅ تنظيف بيانات المصادقة فقط
  Future<void> clearAuthData() async {
  await removeToken();
  await removeRefreshToken();
  await removeUserData();
  await remove('driver_data');
  await remove('session_data');
}

  // ✅ الحصول على جميع المفاتيح
  Set<String> getKeys() {
    return _prefs.getKeys();
  }

  // ✅ التحقق من وجود بيانات مستخدم
  bool hasUserData() {
    return _prefs.containsKey('user_data') && getToken() != null;
  }

  // ✅ حفظ وقت آخر تحديث
  Future<void> setLastUpdateTime(String key) async {
    await _prefs.setString('${key}_last_update', DateTime.now().toIso8601String());
  }

  Future<DateTime?> getLastUpdateTime(String key) async {
    final timeString = _prefs.getString('${key}_last_update');
    if (timeString != null) {
      try {
        return DateTime.parse(timeString);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  // ✅ التحقق من انتهاء صلاحية البيانات المخزنة
  bool isDataExpired(String key, {Duration expiration = const Duration(hours: 1)}) {
    final lastUpdate = getLastUpdateTime(key);
    if (lastUpdate == null) return true;
    
    return DateTime.now().difference(lastUpdate as DateTime) > expiration;
  }
}