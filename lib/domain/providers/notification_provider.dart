// lib/domain/providers/notification_provider.dart
import 'dart:convert';

import 'package:delivery_app/core/services/notification_service.dart';
import 'package:delivery_app/data/local/storage_service.dart';
import 'package:delivery_app/data/models/assigned_order_model.dart';
import 'package:delivery_app/data/models/order_model.dart';
import 'package:flutter/material.dart';

class NotificationProvider with ChangeNotifier {
  final List<AppNotification> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;

  Map<String, bool> _settings = {
    'new_orders': true,
    'order_updates': true,
    'messages': true,
    'earnings': true,
    'system': true,
    'assigned_orders': true, // جديد: للطلبات المُعيَّنة من الإدارة
  };

  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  Map<String, bool> get settings => _settings;

  final NotificationService _notificationService = NotificationService();
  final StorageService _storageService = StorageService();

  NotificationProvider({required NotificationService notificationService}) {
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    await _loadNotificationSettings();
    await loadNotifications();
  }

  Future<void> loadNotificationsFromServer() async {
    _isLoading = true;
    notifyListeners();

    try {
      final serverNotifications =
          await _notificationService.fetchNotificationsFromServer();

      _notifications.clear();

      for (final n in serverNotifications) {
        _notifications.add(AppNotification.fromMap(n));
      }

      _notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      _unreadCount = _notifications.where((n) => !n.isRead).length;

      // خزّن محليًا
      await _storageService.saveNotifications(
        _notifications.map((n) => n.toMap()).toList(),
      );
    } catch (e) {
      debugPrint('❌ فشل تحميل إشعارات السيرفر: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// دالة جديدة: تُستدعى بعد تسجيل الدخول
  Future<void> setupDriverNotifications(String userId, String token) async {
    try {
      debugPrint('إعداد إشعارات السائق للمستخدم: $userId');

      await NotificationService.initialize(); // يهيئ FCM + القنوات + الاستقبال
      await loadNotifications();

      debugPrint('تم إعداد إشعارات السائق بنجاح');
    } catch (e) {
      debugPrint('خطأ أثناء إعداد الإشعارات: $e');
    }
  }

  Future<void> loadNotifications() async {
    _isLoading = true;
    notifyListeners();

    try {
      final stored = await _storageService.getNotifications();
      _notifications.clear();

      for (final map in stored) {
        try {
          _notifications.add(AppNotification.fromMap(map));
        } catch (e) {
          debugPrint('خطأ في تحويل إشعار: $e');
        }
      }

      _notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      _unreadCount = _notifications.where((n) => !n.isRead).length;
    } catch (e) {
      debugPrint('خطأ في تحميل الإشعارات: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// إضافة إشعار عادي (من Socket أو من السيرفر)
  void addNotification(AppNotification notification) {
    if (!_isNotificationEnabled(notification.type)) return;

    _notifications.insert(0, notification);
    if (!notification.isRead) _unreadCount++;
    _saveNotifications();
    _showLocalNotification(notification);
    notifyListeners();
  }

  /// جديد: إضافة طلب مُعيَّن من الإدارة (FCM)
  void addAssignedOrderNotification(AssignedOrderModel order) {
    if (!_settings['assigned_orders']!) return;

    final notification = AppNotification(
      id: 'assigned_${order.id}',
      title: 'طلب جديد مُعيَّن لك!',
      body:
          '#${order.orderNumber} • ${(order.fuelDetails?.fuelLiters ?? 0).toStringAsFixed(0)} لتر ${order.fuelDetails?.fuelTypeName ?? 'وقود'}',
      type: 'assigned_order',
      data: {'orderId': order.id},
      timestamp: DateTime.now(),
    );

    _notifications.insert(0, notification);
    if (!notification.isRead) _unreadCount++;
    _saveNotifications();

    // إظهار الإشعار القوي (شاشة كاملة)
    _notificationService.showAssignedOrderNotification(order);

    notifyListeners();
  }

  bool _isNotificationEnabled(String type) {
    return _settings[type] ?? true;
  }

  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1 && !_notifications[index].isRead) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      _unreadCount--;
      _saveNotifications();
      notifyListeners();
    }
  }

  void markAllAsRead() {
    bool changed = false;
    for (int i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) {
      _unreadCount = 0;
      _saveNotifications();
      notifyListeners();
    }
  }

  void deleteNotification(String notificationId) {
    final n = _notifications.cast<AppNotification?>().firstWhere(
          (n) => n?.id == notificationId,
          orElse: () => null,
        );
    if (n != null && !n.isRead) _unreadCount--;

    _notifications.removeWhere((n) => n.id == notificationId);
    _saveNotifications();
    notifyListeners();
  }

  void clearAllNotifications() {
    _notifications.clear();
    _unreadCount = 0;
    _storageService.saveNotifications([]);
    notifyListeners();
  }

  Future<void> updateNotificationSettings(Map<String, bool> newSettings) async {
    _settings = {..._settings, ...newSettings};
    await _storageService.setString(
        'notification_settings', jsonEncode(_settings));
    notifyListeners();
  }

  List<AppNotification> get assignedNotifications {
    return _notifications.where((n) {
      return n.type.contains('assign') ||
          n.type.contains('assigned') ||
          n.type == 'assigned_driver' ||
          n.type == 'driver_assigned';
    }).toList();
  }

  Future<void> _loadNotificationSettings() async {
    try {
      final json = await _storageService.getString('notification_settings');
      if (json != null) {
        final Map<String, dynamic> map = jsonDecode(json);
        _settings = map.map((key, value) => MapEntry(key, value as bool));
      }
    } catch (e) {
      debugPrint('خطأ في تحميل إعدادات الإشعارات: $e');
    }
  }

  Future<void> _saveNotifications() async {
    final list = _notifications.map((n) => n.toMap()).toList();
    await _storageService.saveNotifications(list);
  }

  /// عرض إشعار محلي عادي (للإشعارات غير المُعيَّنة)
  Future<void> _showLocalNotification(AppNotification notification) async {
    try {
      // استخدم الدوال القديمة في NotificationService إذا كانت موجودة
      // أو اتركها كما هي، لأننا دلوقتي بنعتمد على showAssignedOrderNotification للطلبات المُعيَّنة
      debugPrint('إشعار محلي: ${notification.title}');
    } catch (e) {
      debugPrint('خطأ في عرض الإشعار المحلي: $e');
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}

/// نموذج الإشعار (بدون تغيير تقريبًا)
class AppNotification {
  final String id;
  final String title;
  final String body;
  final String type;
  final Map<String, dynamic> data;
  final DateTime timestamp;
  final bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.data,
    required this.timestamp,
    this.isRead = false,
  });

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      type: map['type'] ?? 'system',
      data: Map<String, dynamic>.from(map['data'] ?? {}),
      timestamp:
          DateTime.parse(map['timestamp'] ?? DateTime.now().toIso8601String()),
      isRead: map['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'type': type,
      'data': data,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
    };
  }

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      type: type,
      data: data,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}
