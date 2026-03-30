// ignore_for_file: unused_local_variable, unused_field

import 'dart:convert';
import 'package:delivery_app/core/languages/app_localizations.dart';
import 'package:delivery_app/core/services/api_service.dart';
import 'package:delivery_app/core/services/auth_service.dart';
import 'package:delivery_app/core/services/location_service.dart';
import 'package:delivery_app/core/services/notification_service.dart';
import 'package:delivery_app/core/theme/app_theme.dart';
import 'package:delivery_app/data/local/storage_service.dart';
import 'package:delivery_app/data/models/assigned_order_model.dart';
import 'package:delivery_app/data/repositories/driver_repository.dart';
import 'package:delivery_app/data/repositories/order_repository.dart';
import 'package:delivery_app/domain/providers/auth_provider.dart';
import 'package:delivery_app/domain/providers/chat_provider.dart';
import 'package:delivery_app/domain/providers/driver_provider.dart';
import 'package:delivery_app/domain/providers/language_provider.dart';
import 'package:delivery_app/domain/providers/location_provider.dart';
import 'package:delivery_app/domain/providers/notification_provider.dart';
import 'package:delivery_app/domain/providers/order_provider.dart';
import 'package:delivery_app/presentation/screens/auth/complete_profile_screen.dart';
import 'package:delivery_app/presentation/screens/auth/login_screen.dart';
import 'package:delivery_app/presentation/screens/auth/register_screen.dart';
import 'package:delivery_app/presentation/screens/auth/splash_screen.dart';
import 'package:delivery_app/presentation/screens/chat/chat_screen.dart';
import 'package:delivery_app/presentation/screens/earnings_screen.dart';
import 'package:delivery_app/presentation/screens/main/home_screen.dart';
import 'package:delivery_app/presentation/screens/main/orders_screen.dart';
import 'package:delivery_app/presentation/screens/notifications/notifications_screen.dart';
import 'package:delivery_app/presentation/screens/orders/order_details_screen.dart';
import 'package:delivery_app/presentation/screens/orders/order_tracking_screen.dart';
import 'package:delivery_app/presentation/screens/settings/settings_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  print('📱 [BG] Message ID: ${message.messageId}');
  print('📦 [BG] Data: ${message.data}');
  print('🔔 [BG] Notification: ${message.notification?.title}');

  try {
    final storageService = StorageService();
    await storageService.init();

    final notifications = await storageService.getNotifications();

    notifications.insert(0, {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'title': message.notification?.title ?? 'إشعار جديد',
      'body': message.notification?.body ?? 'لديك إشعار جديد',
      'type': message.data['type'] ?? 'general',
      'data': message.data,
      'timestamp': DateTime.now().toIso8601String(),
      'isRead': false,
    });

    await storageService.saveNotifications(notifications);

    print('✅ [BG] Notification saved locally');
  } catch (e) {
    print('❌ [BG] Error saving notification: $e');
  }
}

// نموذج AppNotification - إضافته هنا لأنه غير مستورد في الكود السابق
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

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة Firebase الأولية
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  // تهيئة التخزين المحلي
  await StorageService().init();

  // إنشاء الخدمات الأساسية
  final storageService = StorageService();
  final apiService = ApiService();
  final authService = AuthService();
  final locationService = LocationService();

  // إنشاء الـ Repositories
  final driverRepository = DriverRepository(authService: authService);

  final orderRepository = OrderRepository();

  // تهيئة الإشعارات
  await NotificationService.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),

        // DriverProvider مع الـ dependencies المطلوبة
        ChangeNotifierProvider<DriverProvider>(
          create: (_) => DriverProvider(
            driverRepository: driverRepository,
            orderRepository: orderRepository,
            locationService: locationService,
            authService: authService,
          ),
        ),

        // OrderProvider مع الـ dependencies المطلوبة
        ChangeNotifierProvider<OrderProvider>(
          create: (_) => OrderProvider(
            driverRepository: driverRepository,
            orderRepository: orderRepository,
          ),
        ),

        // NotificationProvider
        ChangeNotifierProvider<NotificationProvider>(
          create: (_) => NotificationProvider(
            notificationService: NotificationService(),
          ),
        ),

        // LocationProvider
        ChangeNotifierProvider<LocationProvider>(
          create: (_) => LocationProvider(
            locationService: locationService,
            driverRepository: driverRepository,
          ),
        ),

        // باقي الـ Providers
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // متغير لتخزين رسالة FCM الأولية
  RemoteMessage? _initialMessage;

  @override
  void initState() {
    super.initState();
    _getInitialMessage();
  }

  // الحصول على الرسالة الأولية إذا فُتح التطبيق من إشعار
  Future<void> _getInitialMessage() async {
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      setState(() {
        _initialMessage = initialMessage;
      });

      // تأخير التنقل قليلاً لضمان تهيئة الـ Providers
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleInitialMessage(initialMessage);
      });
    }
  }

  // معالجة الرسالة الأولية
  void _handleInitialMessage(RemoteMessage message) {
    final data = message.data;
    final type = data['type'] ?? 'general';

    _navigateFromNotification(context, type, data);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return MaterialApp(
          title: 'تطبيق السائق',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          locale: languageProvider.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          initialRoute: '/splash',
          routes: {
            '/splash': (_) => const SplashScreen(),
            '/login': (_) => const LoginScreen(),
            '/register': (_) => const RegisterScreen(),
            '/home': (_) => const DriverHomeScreen(),
            '/notifications': (_) => const NotificationsScreen(),
            '/orders': (_) => const OrdersScreen(),
            '/order_tracking': (_) => const OrderTrackingScreen(),
            '/chat': (_) => const ChatScreen(chatId: null, orderId: null),
            '/complete-profile': (_) => const CompleteProfileScreen(),
            '/earnings': (_) => const EarningsScreen(),
            '/settings': (_) => const SettingsScreen(),
            '/order_details': (context) {
              final args = ModalRoute.of(context)?.settings.arguments;

              if (args is String) {
                return OrderDetailsScreen(orderId: args);
              } else if (args is Map<String, dynamic>) {
                final orderId = args['orderId'] as String?;
                return OrderDetailsScreen(orderId: orderId);
              } else {
                return const OrderDetailsScreen(orderId: null);
              }
            },
          },
          onUnknownRoute: (settings) {
            print('🛑 Unknown route: ${settings.name}');
            return MaterialPageRoute(
              builder: (_) => const DriverHomeScreen(),
            );
          },
          builder: (context, child) {
            // إعداد السياق لخدمة الإشعارات
            NotificationService.setAppContext(context);

            return Directionality(
              textDirection: languageProvider.isRTL()
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: child!,
            );
          },
        );
      },
    );
  }

  // معالجة الإشعارات
  void _handleNotification(
      BuildContext context, String type, Map<String, dynamic> data) {
    try {
      final driverProvider =
          Provider.of<DriverProvider>(context, listen: false);
      final notificationProvider =
          Provider.of<NotificationProvider>(context, listen: false);
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);

      switch (type) {
        case 'assigned_order':
          _handleAssignedOrderNotification(context, data, driverProvider,
              notificationProvider, orderProvider);
          break;

        case 'order_update':
          _handleOrderUpdateNotification(
              context, data, driverProvider, orderProvider);
          break;

        case 'new_message':
          _handleNewMessageNotification(context, data, notificationProvider);
          break;

        case 'new_available_order':
          _handleAvailableOrderNotification(context, data, driverProvider,
              orderProvider, notificationProvider);
          break;

        case 'order_assigned': // اسم بديل قد يأتي من السيرفر
          _handleAssignedOrderNotification(context, data, driverProvider,
              notificationProvider, orderProvider);
          break;

        default:
          break;
      }
    } catch (e) {
      print('❌ خطأ في معالجة الإشعار: $e');
    }
  }

  // معالجة طلب مخصص جديد
  void _handleAssignedOrderNotification(
    BuildContext context,
    Map<String, dynamic> data,
    DriverProvider driverProvider,
    NotificationProvider notificationProvider,
    OrderProvider orderProvider,
  ) {
    try {
      // استخراج بيانات الطلب
      final orderJson = data['order'] ?? data;
      Map<String, dynamic> orderData;

      if (orderJson is String) {
        orderData = jsonDecode(orderJson);
      } else {
        orderData = Map<String, dynamic>.from(orderJson);
      }

      // تحويل إلى AssignedOrderModel
      final order = AssignedOrderModel.fromJson(orderData);

      // إضافة للإشعارات
      notificationProvider.addAssignedOrderNotification(order);

      // تحديث DriverProvider
      driverProvider.onNewAssignedOrderReceived(order);

      // تحديث OrderProvider
      orderProvider.addNewOrder(order);

      // إشعار محلي
    } catch (e) {
      print('❌ خطأ في معالجة إشعار الطلب المخصص: $e');
    }
  }

  // معالجة تحديث الطلب
  void _handleOrderUpdateNotification(
    BuildContext context,
    Map<String, dynamic> data,
    DriverProvider driverProvider,
    OrderProvider orderProvider,
  ) {
    try {
      final orderId = data['order_id'] ?? data['orderId'];
      if (orderId != null) {
        // جلب الطلب المحدث وتحديث القوائم
        driverProvider.refreshAllData();
        orderProvider.refreshOrders();

        // إشعار محلي
      }
    } catch (e) {
      print('❌ خطأ في معالجة تحديث الطلب: $e');
    }
  }

  // معالجة رسالة جديدة
  void _handleNewMessageNotification(
    BuildContext context,
    Map<String, dynamic> data,
    NotificationProvider notificationProvider,
  ) {
    try {} catch (e) {
      print('❌ خطأ في معالجة رسالة جديدة: $e');
    }
  }

  // معالجة طلب متاح جديد
  void _handleAvailableOrderNotification(
    BuildContext context,
    Map<String, dynamic> data,
    DriverProvider driverProvider,
    OrderProvider orderProvider,
    NotificationProvider notificationProvider,
  ) {
    try {
      driverProvider.loadAvailableOrders();
      orderProvider.loadAvailableOrders();
    } catch (e) {
      print('❌ خطأ في معالجة طلب متاح جديد: $e');
    }
  }

  // التنقل بناءً على الإشعار
  void _navigateFromNotification(
      BuildContext context, String type, Map<String, dynamic> data) {
    try {
      switch (type) {
        case 'assigned_order':
        case 'order_update':
        case 'order_assigned':
          final orderId = data['order_id'] ?? data['orderId'];
          if (orderId != null && context.mounted) {
            Navigator.of(context).pushNamed(
              '/order_details',
              arguments: orderId,
            );
          }
          break;

        case 'new_message':
          final chatId = data['chat_id'] ?? data['chatId'];
          final orderId = data['order_id'] ?? data['orderId'];
          if ((chatId != null || orderId != null) && context.mounted) {
            Navigator.of(context).pushNamed(
              '/chat',
              arguments: {'chatId': chatId, 'orderId': orderId},
            );
          }
          break;

        case 'new_available_order':
          if (context.mounted) {
            Navigator.of(context).pushNamed('/orders');
          }
          break;

        default:
          if (context.mounted) {
            Navigator.of(context).pushNamed('/notifications');
          }
          break;
      }
    } catch (e) {
      print('❌ خطأ في التنقل من الإشعار: $e');
    }
  }
}
