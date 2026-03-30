import 'dart:convert';
import 'dart:typed_data';

import 'package:delivery_app/core/constants/api_endpoints.dart';
import 'package:delivery_app/data/local/storage_service.dart';
import 'package:delivery_app/data/models/assigned_order_model.dart';
import 'package:delivery_app/domain/providers/driver_provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:delivery_app/core/services/api_service.dart' hide ApiService;

import 'package:rxdart/rxdart.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  final BehaviorSubject<NotificationResponse> _notificationStream =
      BehaviorSubject<NotificationResponse>();

  Stream<NotificationResponse> get notificationStream =>
      _notificationStream.stream;

  // حفظ السياق للتنقل
  static BuildContext? _appContext;
  static void setAppContext(BuildContext context) => _appContext = context;

  // تهيئة الخدمة
  static Future<void> initialize() async {
    final service = NotificationService();

    // إعدادات الإشعارات المحلية
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await service._notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        service._notificationStream.add(response);
        service._handleNotificationTap(response);
      },
    );

    // إنشاء القنوات
    await service._createNotificationChannels();

    // إعداد FCM
    await _setupFirebaseMessaging();

    // // تسجيل توكن FCM
    // await _registerFCMToken();
  }

  static Future<void> _setupFirebaseMessaging() async {
    try {
      // طلب الأذونات
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      // إعداد عرض الإشعارات في المقدمة
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // استقبال الإشعارات في المقدمة
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        _handleIncomingNotification(message);
      });

      // عند فتح التطبيق من الإشعار
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        _handleNotificationOpened(message);
      });

      // عند فتح التطبيق من إشعار وهو مقفول
      final initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationOpened(initialMessage);
      }
    } catch (e) {
      print('❌ فشل في إعداد FCM: $e');
    }
  }

  static Future<void> _registerFCMToken() async {
    try {
      // 📲 جلب FCM Token
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken == null || fcmToken.isEmpty) {
        print('❌ FCM Token غير متوفر');
        return;
      }

      print('✅ FCM Token: $fcmToken');

      final storage = StorageService();
      final api = ApiService();

      // 🔐 جلب JWT Token (مهم await)
      final authToken = await storage.getToken();
      if (authToken == null || authToken.isEmpty) {
        print('❌ لا يوجد auth token – السائق غير مسجل دخول');
        return;
      }

      // ✅ ربط JWT بالـ ApiService
      api.setToken(authToken);

      // 🚀 إرسال FCM Token للسيرفر
      await api.post(
        '/notifications/register-fcm',
        body: {
          'token': fcmToken,
          'platform': 'android',
        },
      );

      print('✅ تم إرسال FCM Token للسيرفر');
    } catch (e) {
      print('❌ فشل في تسجيل FCM Token: $e');
    }

    // 🔄 تحديث التوكن تلقائيًا
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      try {
        if (newToken.isEmpty) return;

        print('🔄 FCM Token refreshed: $newToken');

        final storage = StorageService();
        final api = ApiService();

        final authToken = await storage.getToken();
        if (authToken == null || authToken.isEmpty) {
          print('❌ لا يوجد auth token أثناء تحديث FCM');
          return;
        }

        api.setToken(authToken);

        await api.post(
          '/notifications/register-fcm',
          body: {
            'token': newToken,
            'platform': 'android',
          },
        );

        print('🔄 FCM Token Updated & Sent');
      } catch (e) {
        print('❌ فشل تحديث FCM Token: $e');
      }
    });
  }

  Future<List<Map<String, dynamic>>> fetchNotificationsFromServer() async {
    final api = ApiService();

    final res = await api.get('/notifications/my-notifications');

    return List<Map<String, dynamic>>.from(res['data']);
  }

  static Future<void> registerFCMAfterLogin() async {
    try {
      // 1️⃣ JWT من التخزين
      final storage = StorageService();
      final jwtToken = await storage.getToken();

      if (jwtToken == null || jwtToken.isEmpty) {
        throw Exception('JWT token is missing');
      }

      // 2️⃣ اربط JWT بـ ApiService (Singleton)
      final api = ApiService();
      api.setToken(jwtToken);

      // ⏳ تأخير بسيط لضمان إن الهيدر اتثبت
      await Future.delayed(const Duration(milliseconds: 300));

      // 3️⃣ FCM Token
      final fcmToken = await FirebaseMessaging.instance.getToken();

      if (fcmToken == null || fcmToken.isEmpty) {
        throw Exception('FCM token is required');
      }

      print('📱 FCM Token: $fcmToken');
      print('🔐 JWT Token is set');

      await api.post(
        '/notifications/register-fcm',
        body: {
          'token': fcmToken,
          'platform': 'android',
        },
      );

      print('✅ FCM Token registered successfully');
    } catch (e) {
      print('❌ Error registering FCM after login: $e');
      // ❌ متعملش rethrow عشان ما تكسرش تسجيل الدخول
    }
  }

  static void _handleIncomingNotification(RemoteMessage message) {
    print('📨 إشعار وارد: ${message.data}');

    try {
      final data = message.data;
      final notification = message.notification;

      if (data['type'] == 'new_assigned_order') {
        // معالجة الطلب المخصص
        _handleNewAssignedOrder(data);
      } else if (data['type'] == 'order_status_update') {
        // معالجة تحديث حالة الطلب
        _handleOrderStatusUpdate(data);
      } else if (notification != null) {
        // إشعار عادي
        final service = NotificationService();
        service.showBasicNotification(
          title: notification.title ?? 'إشعار',
          body: notification.body ?? 'هناك إشعار جديد',
          payload: data,
        );
      }
    } catch (e) {
      print('❌ خطأ في معالجة الإشعار: $e');
    }
  }

  static void _handleNewAssignedOrder(Map<String, dynamic> data) {
    try {
      final orderJson = data['order'] ?? data;
      AssignedOrderModel order;

      if (orderJson is String) {
        order = AssignedOrderModel.fromJson(jsonDecode(orderJson));
      } else if (orderJson is Map<String, dynamic>) {
        order = AssignedOrderModel.fromJson(orderJson);
      } else {
        print('❌ تنسيق بيانات الطلب غير صالح');
        return;
      }

      final service = NotificationService();
      service.showAssignedOrderNotification(order);

      // تحديث Provider
      if (_appContext != null) {
        final driverProvider =
            Provider.of<DriverProvider>(_appContext!, listen: false);
        driverProvider.onNewAssignedOrder(order as Map<String, dynamic>);
      }
    } catch (e) {
      print('❌ خطأ في معالجة الطلب المخصص: $e');
    }
  }

  static void _handleOrderStatusUpdate(Map<String, dynamic> data) {
    try {
      final service = NotificationService();
      final orderId = data['orderId'] as String? ?? '';
      final status = data['status'] as String? ?? '';
      final orderNumber = data['orderNumber'] as String? ?? '';

      service.showOrderUpdateNotification(
        orderId: orderId,
        orderNumber: orderNumber,
        status: status,
      );
    } catch (e) {
      print('❌ خطأ في معالجة تحديث حالة الطلب: $e');
    }
  }

  static void _handleNotificationOpened(RemoteMessage message) {
    try {
      final data = message.data;
      final orderId = data['orderId'] as String?;

      if (orderId != null && _appContext != null) {
        Navigator.of(_appContext!).pushNamed(
          '/order_details',
          arguments: orderId,
        );
      }
    } catch (e) {
      print('❌ خطأ في معالجة فتح الإشعار: $e');
    }
  }

  void _handleNotificationTap(NotificationResponse response) {
    if (response.payload == null) return;

    try {
      final payload = jsonDecode(response.payload!);
      final orderId = payload['orderId'] as String?;
      final screen = payload['screen'] as String?;

      if (orderId != null && _appContext != null) {
        if (screen == 'order_details') {
          Navigator.of(_appContext!).pushNamed(
            '/order_details',
            arguments: orderId,
          );
        } else if (screen == 'chat') {
          final chatId = payload['chatId'] as String?;
          if (chatId != null) {
            Navigator.of(_appContext!).pushNamed(
              '/chat',
              arguments: {'orderId': orderId, 'chatId': chatId},
            );
          }
        }
      }
    } catch (e) {
      print('❌ خطأ في تحليل payload: $e');
    }
  }

  // إشعار طلب مخصص (من الإدارة)
  Future<void> showAssignedOrderNotification(AssignedOrderModel order) async {
    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'assigned_orders_channel',
      'طلبات معينة من الإدارة',
      channelDescription: 'إشعارات الطلبات المعينة لك مباشرة',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound('notification'),
      enableVibration: true,
      vibrationPattern: Int64List.fromList(const [0, 500, 1000, 500]),
      color: const Color(0xFF00BFFF),
      ticker: 'طلب معين لك الآن!',
      fullScreenIntent: true,
      autoCancel: false,
      ongoing: true,
      category: AndroidNotificationCategory.call,
      channelShowBadge: true,
      onlyAlertOnce: false,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
      interruptionLevel: InterruptionLevel.critical,
    );

    await _notifications.show(
      order.id.hashCode.abs(),
      '🚚 طلب جديد معين لك',
      '#${order.orderNumber} • ${order.orderSummary}',
      NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: jsonEncode({
        'type': 'assigned_order',
        'orderId': order.id,
        'orderNumber': order.orderNumber,
        'screen': 'order_details',
      }),
    );
  }

  // إشعار طلب جديد متاح
  Future<void> showNewOrderNotification(AssignedOrderModel order) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'available_orders_channel',
      'طلبات متاحة',
      channelDescription: 'إشعارات الطلبات الجديدة المتاحة',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('notification'),
      enableVibration: true,
      color: Color(0xFF4CAF50),
      ticker: 'طلب جديد متاح',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
      interruptionLevel: InterruptionLevel.active,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      '📦 طلب جديد متاح',
      '#${order.orderNumber} • ${order.orderSummary} • ${order.totalAmount.toStringAsFixed(2)} ر.س',
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: jsonEncode({
        'type': 'new_order',
        'orderId': order.id,
        'orderNumber': order.orderNumber,
        'screen': 'order_details',
      }),
    );
  }

  // إشعار تحديث حالة الطلب
  Future<void> showOrderUpdateNotification({
    required String orderId,
    required String orderNumber,
    required String status,
    String? note,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'order_updates_channel',
      'تحديثات الطلبات',
      channelDescription: 'إشعارات تحديثات حالة الطلبات',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      color: Color(0xFFFF9800),
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
    );

    final statusText = _getStatusText(status);
    final body = note != null ? '$statusText - $note' : statusText;

    await _notifications.show(
      orderId.hashCode.abs(),
      '🔄 تحديث حالة الطلب #$orderNumber',
      body,
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: jsonEncode({
        'type': 'order_update',
        'orderId': orderId,
        'orderNumber': orderNumber,
        'status': status,
        'screen': 'order_details',
      }),
    );
  }

  // إشعار محادثة
  Future<void> showChatNotification({
    required String chatId,
    required String senderName,
    required String message,
    required String orderId,
    required String orderNumber,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'chat_channel',
      'المحادثات',
      channelDescription: 'إشعارات الرسائل والمكالمات',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      color: Color(0xFF2196F3),
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      '💬 رسالة جديدة من $senderName',
      '#$orderNumber: ${message.length > 50 ? '${message.substring(0, 50)}...' : message}',
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: jsonEncode({
        'type': 'chat_message',
        'chatId': chatId,
        'orderId': orderId,
        'orderNumber': orderNumber,
        'screen': 'chat',
      }),
    );
  }

  // إشعار أرباح
  Future<void> showEarningsNotification({
    required double amount,
    required String period,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'earnings_channel',
      'الأرباح',
      channelDescription: 'إشعارات الأرباح والمدفوعات',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      playSound: true,
      color: Color(0xFF8BC34A),
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      '💰 أرباح جديدة',
      'لقد ربحت ${amount.toStringAsFixed(2)} ر.س لهذا $period',
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: jsonEncode({
        'type': 'earnings',
        'amount': amount,
        'screen': 'earnings',
      }),
    );
  }

  // إشعار أساسي
  Future<void> showBasicNotification({
    required String title,
    required String body,
    Map<String, dynamic>? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'general_channel',
      'عام',
      channelDescription: 'إشعارات عامة',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: payload != null ? jsonEncode(payload) : null,
    );
  }

  // إنشاء قنوات الإشعارات
  Future<void> _createNotificationChannels() async {
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin == null) return;

    const AndroidNotificationChannel assignedOrdersChannel =
        AndroidNotificationChannel(
      'assigned_orders_channel',
      'طلبات معينة من الإدارة',
      description: 'إشعارات قوية للطلبات المعينة لك مباشرة',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    const AndroidNotificationChannel availableOrdersChannel =
        AndroidNotificationChannel(
      'available_orders_channel',
      'طلبات متاحة',
      description: 'إشعارات الطلبات الجديدة المتاحة',
      importance: Importance.high,
    );

    const AndroidNotificationChannel orderUpdatesChannel =
        AndroidNotificationChannel(
      'order_updates_channel',
      'تحديثات الطلبات',
      description: 'إشعارات تحديثات حالة الطلبات',
      importance: Importance.high,
    );

    const AndroidNotificationChannel chatChannel = AndroidNotificationChannel(
      'chat_channel',
      'المحادثات',
      description: 'إشعارات الرسائل والمكالمات',
      importance: Importance.high,
    );

    const AndroidNotificationChannel earningsChannel =
        AndroidNotificationChannel(
      'earnings_channel',
      'الأرباح',
      description: 'إشعارات الأرباح والمدفوعات',
      importance: Importance.defaultImportance,
    );

    const AndroidNotificationChannel generalChannel =
        AndroidNotificationChannel(
      'general_channel',
      'عام',
      description: 'إشعارات عامة',
      importance: Importance.high,
    );

    await androidPlugin.createNotificationChannel(assignedOrdersChannel);
    await androidPlugin.createNotificationChannel(availableOrdersChannel);
    await androidPlugin.createNotificationChannel(orderUpdatesChannel);
    await androidPlugin.createNotificationChannel(chatChannel);
    await androidPlugin.createNotificationChannel(earningsChannel);
    await androidPlugin.createNotificationChannel(generalChannel);
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'الطلب معلق';
      case 'approved':
        return 'تمت الموافقة على الطلب';
      case 'waiting_payment':
        return 'بانتظار الدفع';
      case 'processing':
        return 'جاري التحضير';
      case 'ready_for_delivery':
        return 'جاهز للتوصيل';
      case 'assigned_to_driver':
        return 'تم تعيين الطلب للسائق';
      case 'picked_up':
        return 'تم استلام الطلب';
      case 'in_transit':
        return 'قيد التوصيل';
      case 'delivered':
        return 'تم التسليم';
      case 'completed':
        return 'تم إكمال الطلب';
      case 'cancelled':
        return 'تم إلغاء الطلب';
      default:
        return status;
    }
  }

  // تنظيف الإشعارات
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }
}
