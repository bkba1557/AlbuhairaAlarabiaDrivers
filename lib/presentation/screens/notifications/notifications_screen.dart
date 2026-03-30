// lib/presentation/screens/notifications/notifications_screen.dart
import 'package:delivery_app/domain/providers/notification_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _loadedOnce = false;

  @override
  void initState() {
    super.initState();

    /// 🔥 تحميل الإشعارات بعد بناء الـ context
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_loadedOnce) return;
      _loadedOnce = true;

      final provider = context.read<NotificationProvider>();

      // 1️⃣ حمّل من السيرفر (الأساسي)
      await provider.loadNotificationsFromServer();

      // 2️⃣ fallback: لو السيرفر رجع فاضي → حمّل المحلي
      if (provider.notifications.isEmpty) {
        await provider.loadNotifications();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإشعارات'),
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, notificationProvider, child) {
              if (notificationProvider.unreadCount > 0) {
                return TextButton(
                  onPressed: () => notificationProvider.markAllAsRead(),
                  child: const Text('تعيين الكل كمقروء'),
                );
              }
              return const SizedBox();
            },
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, notificationProvider, child) {
          if (notificationProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (notificationProvider.assignedNotifications.isEmpty) {
            return const EmptyNotifications();
          }

          return NotificationsList(
            notifications: notificationProvider.assignedNotifications,
            onNotificationTap: (notification) {
              _handleNotificationTap(context, notification);
            },
            onDelete: (notificationId) {
              notificationProvider.deleteNotification(notificationId);
            },
          );
        },
      ),
    );
  }

  void _handleNotificationTap(
      BuildContext context, AppNotification notification) {
    // تعيين كمقروء
    context.read<NotificationProvider>().markAsRead(notification.id);

    // التنقل حسب نوع الإشعار
    switch (notification.type) {
      case 'new_order':
      case 'order_update':
        Navigator.pushNamed(
          context,
          '/order_details',
          arguments: notification.data['orderId'],
        );
        break;

      case 'new_message':
        Navigator.pushNamed(
          context,
          '/chat',
          arguments: {
            'chatId': notification.data['chatId'],
            'orderId': notification.data['orderId'],
          },
        );
        break;

      case 'earnings_update':
        Navigator.pushNamed(context, '/earnings');
        break;
    }
  }
}

class NotificationsList extends StatelessWidget {
  final List<AppNotification> notifications;
  final Function(AppNotification) onNotificationTap;
  final Function(String) onDelete;

  const NotificationsList({
    Key? key,
    required this.notifications,
    required this.onNotificationTap,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        final notification = notifications[index];

        return Dismissible(
          key: Key(notification.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) => onDelete(notification.id),
          child: NotificationItem(
            notification: notification,
            onTap: () => onNotificationTap(notification),
          ),
        );
      },
    );
  }
}

class NotificationItem extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const NotificationItem({
    Key? key,
    required this.notification,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      color: notification.isRead ? Colors.white : Colors.blue[50],
      child: ListTile(
        leading: _getNotificationIcon(notification.type),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight:
                notification.isRead ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.body),
            const SizedBox(height: 4),
            Text(
              _formatTime(notification.timestamp),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: !notification.isRead
            ? Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              )
            : null,
        onTap: onTap,
      ),
    );
  }

  Widget _getNotificationIcon(String type) {
    IconData icon;
    Color color;

    switch (type) {
      case 'assigned_order':
      case 'new_order':
        icon = Icons.local_shipping;
        color = Colors.green;
        break;

      case 'order_update':
        icon = Icons.update;
        color = Colors.blue;
        break;

      case 'new_message':
        icon = Icons.chat;
        color = Colors.purple;
        break;

      case 'earnings_update':
        icon = Icons.attach_money;
        color = Colors.amber;
        break;

      default:
        icon = Icons.notifications;
        color = Colors.grey;
    }

    return CircleAvatar(
      backgroundColor: color.withOpacity(0.2),
      child: Icon(icon, color: color, size: 20),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'الآن';
    } else if (difference.inHours < 1) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else if (difference.inDays < 1) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} يوم';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }
}

class EmptyNotifications extends StatelessWidget {
  const EmptyNotifications({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد إشعارات',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'سيظهر هنا أي إشعارات جديدة تتلقاها',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}
