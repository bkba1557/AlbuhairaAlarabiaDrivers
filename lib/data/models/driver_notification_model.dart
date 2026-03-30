import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:delivery_app/data/models/assigned_order_model.dart';

// 🔔 موديل إشعارات السائق المتكامل
class DriverNotificationModel {
  final String id;
  final String type;
  final String title;
  final String body;
  final Map<String, dynamic>? data;
  final DateTime timestamp;
  final bool isRead;
  final String? orderId;
  final String? orderNumber;

  DriverNotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.data,
    required this.timestamp,
    this.isRead = false,
    this.orderId,
    this.orderNumber,
  });

  factory DriverNotificationModel.fromJson(Map<String, dynamic> json) {
    return DriverNotificationModel(
      id: json['id'] ?? json['_id'] ?? '',
      type: json['type'] ?? 'info',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      data: json['data'] != null 
          ? Map<String, dynamic>.from(json['data']) 
          : null,
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      isRead: json['isRead'] ?? false,
      orderId: json['orderId'],
      orderNumber: json['orderNumber'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'body': body,
      'data': data,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'orderId': orderId,
      'orderNumber': orderNumber,
    };
  }

  // ✅ أنواع الإشعارات
  factory DriverNotificationModel.newOrder(AssignedOrderModel order) {
    return DriverNotificationModel(
      id: 'notif_new_${order.id}_${DateTime.now().millisecondsSinceEpoch}',
      type: 'new_order',
      title: '🚚 طلب جديد مخصص لك',
      body: 'تم تعيين طلب #${order.orderNumber} لك - ${order.orderSummary}',
      timestamp: DateTime.now(),
      orderId: order.id,
      orderNumber: order.orderNumber,
    );
  }

  factory DriverNotificationModel.statusUpdate(String orderNumber, String newStatus) {
    return DriverNotificationModel(
      id: 'notif_status_${orderNumber}_${DateTime.now().millisecondsSinceEpoch}',
      type: 'status_update',
      title: '🔄 تحديث حالة الطلب',
      body: 'تم تحديث حالة الطلب #$orderNumber إلى $newStatus',
      timestamp: DateTime.now(),
      orderNumber: orderNumber,
    );
  }

  factory DriverNotificationModel.paymentReceived(String orderNumber, double amount) {
    return DriverNotificationModel(
      id: 'notif_payment_${orderNumber}_${DateTime.now().millisecondsSinceEpoch}',
      type: 'payment',
      title: '💰 استلام دفعة',
      body: 'تم استلام دفعة بقيمة $amount ريال للطلب #$orderNumber',
      timestamp: DateTime.now(),
      orderNumber: orderNumber,
    );
  }

  factory DriverNotificationModel.system(String title, String body) {
    return DriverNotificationModel(
      id: 'notif_system_${DateTime.now().millisecondsSinceEpoch}',
      type: 'system',
      title: title,
      body: body,
      timestamp: DateTime.now(),
    );
  }

  // ✅ أيقونة حسب النوع
  IconData get icon {
    switch (type) {
      case 'new_order':
        return Icons.local_shipping;
      case 'status_update':
        return Icons.update;
      case 'payment':
        return Icons.payment;
      case 'system':
        return Icons.info;
      default:
        return Icons.notifications;
    }
  }

  Color get iconColor {
    switch (type) {
      case 'new_order':
        return Colors.blue;
      case 'status_update':
        return Colors.green;
      case 'payment':
        return Colors.green;
      case 'system':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  // ✅ وصف مختصر
  String get summary => '$title: $body';

  // ✅ علامة الإشعار (إذا كان غير مقروء)
  Widget get badge {
    if (!isRead) {
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
        ),
      );
    }
    return const SizedBox.shrink();
  }

  // ✅ تحديث حالة القراءة
  DriverNotificationModel markAsRead() {
    return DriverNotificationModel(
      id: id,
      type: type,
      title: title,
      body: body,
      data: data,
      timestamp: timestamp,
      isRead: true,
      orderId: orderId,
      orderNumber: orderNumber,
    );
  }
}

// 📋 موديل قائمة إشعارات السائق
class DriverNotificationsList {
  final List<DriverNotificationModel> notifications;
  final int unreadCount;
  final DateTime lastUpdated;

  DriverNotificationsList({
    required this.notifications,
    required this.unreadCount,
    required this.lastUpdated,
  });

  factory DriverNotificationsList.fromJson(Map<String, dynamic> json) {
    final notificationsList = (json['notifications'] as List? ?? [])
        .map((item) => DriverNotificationModel.fromJson(item))
        .toList();
    
    return DriverNotificationsList(
      notifications: notificationsList,
      unreadCount: json['unreadCount'] ?? 0,
      lastUpdated: DateTime.parse(json['lastUpdated'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notifications': notifications.map((n) => n.toJson()).toList(),
      'unreadCount': unreadCount,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  // ✅ إضافة إشعار جديد
  DriverNotificationsList addNotification(DriverNotificationModel notification) {
    return DriverNotificationsList(
      notifications: [notification, ...notifications],
      unreadCount: notification.isRead ? unreadCount : unreadCount + 1,
      lastUpdated: DateTime.now(),
    );
  }

  // ✅ تحديد جميع الإشعارات كمقروءة
  DriverNotificationsList markAllAsRead() {
    final updatedNotifications = notifications
        .map((n) => n.markAsRead())
        .toList();
    
    return DriverNotificationsList(
      notifications: updatedNotifications,
      unreadCount: 0,
      lastUpdated: DateTime.now(),
    );
  }

  // ✅ تصفية الإشعارات حسب النوع
  List<DriverNotificationModel> filterByType(String type) {
    return notifications.where((n) => n.type == type).toList();
  }

  // ✅ الإشعارات المتعلقة بطلب معين
  List<DriverNotificationModel> getOrderNotifications(String orderId) {
    return notifications
        .where((n) => n.orderId == orderId || n.orderNumber?.contains(orderId) == true)
        .toList();
  }

  // ✅ آخر 5 إشعارات
  List<DriverNotificationModel> get recentNotifications {
    return notifications.take(5).toList();
  }

  // ✅ فئات الإشعارات
  Map<String, List<DriverNotificationModel>> get categorizedNotifications {
    final categories = <String, List<DriverNotificationModel>>{};
    
    for (final notification in notifications) {
      categories.putIfAbsent(notification.type, () => []).add(notification);
    }
    
    return categories;
  }
}