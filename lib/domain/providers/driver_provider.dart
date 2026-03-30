// import 'dart:async';
// import 'dart:convert';
// import 'dart:ui';
// import 'package:delivery_app/core/services/api_service.dart';
// import 'package:delivery_app/core/services/auth_service.dart';
// import 'package:delivery_app/core/services/location_service.dart';
// import 'package:delivery_app/data/models/driver_model.dart';
// import 'package:delivery_app/data/models/assigned_order_model.dart';
// import 'package:delivery_app/data/models/location_model.dart';
// import 'package:delivery_app/data/repositories/driver_repository.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// class DriverProvider with ChangeNotifier {
//   // البيانات الأساسية
//   DriverModel? _driver;
//   List<AssignedOrderModel> _assignedOrders = [];
//   List<AssignedOrderModel> _availableOrders = [];
//   List<AssignedOrderModel> _completedOrders = [];
//   Map<String, dynamic> _stats = {};
//   Map<String, dynamic> _earnings = {};
//   List<Map<String, dynamic>> _notifications = [];

//   // الحالات
//   bool _isOnline = false;
//   bool _isLoading = false;
//   bool _isInitialized = false;
//   String? _error;
//   LocationModel? _currentLocation;
//   Stream<LocationModel>? _locationStream;

//   // للإشعارات الفورية
//   List<Map<String, dynamic>> _pendingNotifications = [];
//   Timer? _pollingTimer;
//   StreamSubscription? _ordersStream;

//   // Getters
//   DriverModel? get driver => _driver;
//   List<AssignedOrderModel> get assignedOrders => _assignedOrders;
//   List<AssignedOrderModel> get availableOrders => _availableOrders;
//   List<AssignedOrderModel> get completedOrders => _completedOrders;
//   Map<String, dynamic> get stats => _stats;
//   Map<String, dynamic> get earnings => _earnings;
//   List<Map<String, dynamic>> get notifications => _notifications;
//   List<Map<String, dynamic>> get pendingNotifications => _pendingNotifications;
//   bool get isOnline => _isOnline;
//   bool get isLoading => _isLoading;
//   bool get isInitialized => _isInitialized;
//   String? get error => _error;
//   LocationModel? get currentLocation => _currentLocation;
//   bool get hasActiveOrders => _assignedOrders.isNotEmpty;
//   bool get hasAvailableOrders => _availableOrders.isNotEmpty;
//   bool get hasNotifications => _notifications.isNotEmpty;
//   bool get hasPendingNotifications => _pendingNotifications.isNotEmpty;
//   bool get canAcceptOrders => _driver != null &&
//                             _driver!.isActive &&
//                             _driver!.isVerified &&
//                             isOnline;

//   // الخدمات
//   final DriverRepository _driverRepository;
//   final LocationService _locationService;
//   final AuthService _authService;
//   final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
//   final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
//       FlutterLocalNotificationsPlugin();
//   final ApiService _apiService = ApiService();

//   // Constructor
//   DriverProvider({
//     required DriverRepository driverRepository,
//     required LocationService locationService,
//     required AuthService authService,
//   })  : _driverRepository = driverRepository,
//         _locationService = locationService,
//         _authService = authService;

//   // ✅ تهيئة السائق
//   Future<void> initializeDriver() async {
//     if (_isLoading || _isInitialized) return;

//     _isLoading = true;
//     _error = null;
//     _safeNotifyListeners();

//     try {
//       print('🚗 بدء تهيئة السائق...');

//       // 1. التحقق من المصادقة

//       // 2. تحميل بيانات السائق
//       await _loadDriverProfile();

//       if (_driver == null) {
//         throw Exception('فشل في تحميل بيانات السائق');
//       }

//       // 3. تهيئة الموقع
//       await _initializeLocation();

//       // 4. تهيئة الإشعارات
//       await _initializeNotifications();

//       // 5. تحميل البيانات الأولية
//       await _loadInitialData();

//       // 6. تحديث حالة الاتصال
//       await updateOnlineStatus(true);

//       // 7. بدء متابعة تحديثات الطلبات
//       _startOrdersPolling();

//       _isInitialized = true;
//       print('✅ تم تهيئة السائق بنجاح: ${_driver!.name}');

//     } catch (e) {
//       _error = 'فشل في تهيئة السائق: ${e.toString()}';
//       print('❌ خطأ في تهيئة السائق: $e');

//       if (_isAuthError(e)) {
//         await _handleAuthError();
//       }
//     } finally {
//       _isLoading = false;
//       _safeNotifyListeners();
//     }
//   }

//   // 👤 تحميل بيانات السائق
//   Future<void> _loadDriverProfile() async {
//     try {
//       print('👤 جاري تحميل بيانات السائق...');
//       _driver = await _driverRepository.getDriverProfile();

//       if (_driver != null) {
//         print('✅ تم تحميل بيانات السائق: ${_driver!.name}');
//         _isOnline = _driver!.isOnline;
//       } else {
//         throw Exception('فشل في تحميل بيانات السائق');
//       }
//     } catch (e) {
//       print('❌ خطأ في تحميل بيانات السائق: $e');
//       rethrow;
//     }
//   }

//   // 📍 تهيئة الموقع
//   Future<void> _initializeLocation() async {
//     try {
//       print('📍 تهيئة خدمات الموقع...');

//       final locationEnabled = await _locationService.isLocationEnabled();
//       if (!locationEnabled) {
//         throw Exception('يجب تفعيل خدمات الموقع');
//       }

//       final permission = await _locationService.requestPermission();
//       if (!permission) {
//         throw Exception('يجب منح إذن الوصول للموقع');
//       }

//       // الحصول على الموقع الحالي
//       _currentLocation = await _locationService.getCurrentLocation();

//       // بدء تتبع الموقع
//       _locationStream = _locationService.locationStream;
//       _locationStream?.listen((location) {
//         _currentLocation = location;
//         _updateDriverLocation(location);
//       });

//       // تحديث الموقع للسيرفر
//       await _updateDriverLocation(_currentLocation!);

//       print('✅ تم تهيئة الموقع: ${_currentLocation!.address}');
//     } catch (e) {
//       print('⚠️ خطأ في تهيئة الموقع: $e');
//       throw Exception('فشل في تهيئة خدمات الموقع');
//     }
//   }

//   // 🔔 تهيئة الإشعارات
//   Future<void> _initializeNotifications() async {
//     try {
//       print('🔔 تهيئة نظام الإشعارات...');

//       // FCM
//       await _initializeFirebaseMessaging();

//       // الإشعارات المحلية
//       await _initializeLocalNotifications();

//       // تحديث FCM Token إذا لزم
//       await _updateFCMTokenIfNeeded();

//       print('✅ تم تهيئة نظام الإشعارات');
//     } catch (e) {
//       print('⚠️ خطأ في تهيئة الإشعارات: $e');
//     }
//   }

//   // 📊 تحميل البيانات الأولية
//   Future<void> _loadInitialData() async {
//     try {
//       print('📊 جاري تحميل البيانات الأولية...');

//       await Future.wait([
//         _loadAssignedOrders(),
//         _loadAvailableOrders(),
//         _loadCompletedOrders(),
//         _loadDriverStats(),
//         _loadDriverEarnings(),
//         _loadNotifications(),
//       ]);

//       print('✅ تم تحميل البيانات الأولية');
//     } catch (e) {
//       print('⚠️ خطأ في تحميل البيانات الأولية: $e');
//     }
//   }

//   // 🚚 تحميل الطلبات المخصصة
//   Future<void> _loadAssignedOrders() async {
//     try {
//       print('📦 جاري تحميل الطلبات المخصصة...');
//       final orders = await _driverRepository.getAssignedOrders();
//       _assignedOrders = orders;
//       print('✅ تم تحميل ${orders.length} طلب مخصص');
//     } catch (e) {
//       print('❌ خطأ في تحميل الطلبات المخصصة: $e');
//       _assignedOrders = [];
//     }
//   }

//   // 📋 تحميل الطلبات المتاحة
//   Future<void> _loadAvailableOrders() async {
//     try {
//       print('📋 جاري تحميل الطلبات المتاحة...');
//       final orders = await _driverRepository.getAvailableOrders();
//       _availableOrders = orders;
//       print('✅ تم تحميل ${orders.length} طلب متاح');
//     } catch (e) {
//       print('❌ خطأ في تحميل الطلبات المتاحة: $e');
//       _availableOrders = [];
//     }
//   }

//   // ✅ تحميل الطلبات المكتملة
//   Future<void> _loadCompletedOrders() async {
//     try {
//       print('✅ جاري تحميل الطلبات المكتملة...');
//       // يمكنك إضافة فلتر للحالة أو استخدام API خاص
//       final allOrders = await _driverRepository.getAssignedOrders();
//       _completedOrders = allOrders.where((order) => order.isOrderCompleted).toList();
//       print('✅ تم تحميل ${_completedOrders.length} طلب مكتمل');
//     } catch (e) {
//       print('❌ خطأ في تحميل الطلبات المكتملة: $e');
//       _completedOrders = [];
//     }
//   }

//   // 📊 تحميل إحصائيات السائق
//   Future<void> _loadDriverStats() async {
//     try {
//       print('📊 جاري تحميل إحصائيات السائق...');
//       _stats = await _driverRepository.getStats();
//       print('✅ تم تحميل الإحصائيات');
//     } catch (e) {
//       print('❌ خطأ في تحميل الإحصائيات: $e');
//       _stats = {};
//     }
//   }

//   // 💰 تحميل أرباح السائق
//   Future<void> _loadDriverEarnings() async {
//     try {
//       print('💰 جاري تحميل أرباح السائق...');
//       _earnings = await _driverRepository.getEarnings();
//       print('✅ تم تحميل الأرباح');
//     } catch (e) {
//       print('❌ خطأ في تحميل الأرباح: $e');
//       _earnings = {};
//     }
//   }

//   // 🔔 تحميل الإشعارات
//   Future<void> _loadNotifications() async {
//     try {
//       print('🔔 جاري تحميل الإشعارات...');
//       _notifications = await _driverRepository.getNotifications();
//       print('✅ تم تحميل ${_notifications.length} إشعار');
//     } catch (e) {
//       print('❌ خطأ في تحميل الإشعارات: $e');
//       _notifications = [];
//     }
//   }

//   // ⚡ تحديث حالة الاتصال
//   Future<void> updateOnlineStatus(bool online) async {
//     try {
//       print('⚡ تحديث حالة الاتصال: ${online ? "متصل" : "غير متصل"}');

//       _isOnline = online;
//       await _driverRepository.updateOnlineStatus(online);

//       // تحديث السائق محلياً
//       if (_driver != null) {
//         _driver = _driver!.updateStatus(online);
//       }

//       _safeNotifyListeners();

//       if (online) {
//         print('🟢 السائق متصل الآن');
//       } else {
//         print('🔴 السائق غير متصل الآن');
//       }
//     } catch (e) {
//       print('❌ خطأ في تحديث حالة الاتصال: $e');
//       _error = 'فشل في تحديث حالة الاتصال';
//       _safeNotifyListeners();
//     }
//   }

//   // 📍 تحديث موقع السائق
//   Future<void> _updateDriverLocation(LocationModel location) async {
//     try {
//       await _driverRepository.updateLocation(
//         lat: location.lat,
//         lng: location.lng,
//         address: location.address,
//       );

//       // تحديث السائق محلياً
//       if (_driver != null) {
//         _driver = _driver!.updateLocation(
//           location.lat,
//           location.lng,
//           location.address
//         );
//       }
//     } catch (e) {
//       print('⚠️ خطأ في تحديث الموقع: $e');
//     }
//   }

//   // ✅ قبول طلب متاح
//   Future<bool> acceptOrder(String orderId) async {
//     try {
//       print('✅ قبول الطلب: $orderId');
//       _isLoading = true;
//       _safeNotifyListeners();

//       final acceptedOrder = await _driverRepository.acceptAvailableOrder(orderId);

//       // تحديث القوائم المحلية
//       _availableOrders.removeWhere((order) => order.id == orderId);
//       _assignedOrders.insert(0, acceptedOrder);

//       // إشعار بنجاح القبول
//       await _showSuccessNotification(
//         title: 'تم قبول الطلب',
//         body: 'تم قبول الطلب #${acceptedOrder.orderNumber} بنجاح',
//       );

//       _isLoading = false;
//       _safeNotifyListeners();
//       return true;

//     } catch (e) {
//       print('❌ فشل في قبول الطلب: $e');
//       _error = 'فشل في قبول الطلب: ${e.toString()}';
//       _isLoading = false;
//       _safeNotifyListeners();
//       return false;
//     }
//   }

//   // 🔄 تحديث حالة الطلب
//   Future<bool> updateOrderStatus({
//     required String orderId,
//     required String status,
//     String? note,
//   }) async {
//     try {
//       print('🔄 تحديث حالة الطلب $orderId إلى $status');
//       _isLoading = true;
//       _safeNotifyListeners();

//       final updatedOrder = await _driverRepository.updateOrderStatus(
//         orderId: orderId,
//         status: status,
//         note: note,
//       );

//       // تحديث القوائم المحلية
//       _updateOrderInLists(updatedOrder);

//       _isLoading = false;
//       _safeNotifyListeners();
//       return true;

//     } catch (e) {
//       print('❌ فشل في تحديث حالة الطلب: $e');
//       _error = 'فشل في تحديث حالة الطلب';
//       _isLoading = false;
//       _safeNotifyListeners();
//       return false;
//     }
//   }

//   // 📊 تحديث الطلب في القوائم المحلية
//   void _updateOrderInLists(AssignedOrderModel updatedOrder) {
//     // البحث في جميع القوائم وتحديثها
//     for (int i = 0; i < _assignedOrders.length; i++) {
//       if (_assignedOrders[i].id == updatedOrder.id) {
//         _assignedOrders[i] = updatedOrder;
//         break;
//       }
//     }

//     for (int i = 0; i < _availableOrders.length; i++) {
//       if (_availableOrders[i].id == updatedOrder.id) {
//         _availableOrders[i] = updatedOrder;
//         break;
//       }
//     }

//     for (int i = 0; i < _completedOrders.length; i++) {
//       if (_completedOrders[i].id == updatedOrder.id) {
//         _completedOrders[i] = updatedOrder;
//         break;
//       }
//     }

//     // نقل الطلب للقائمة المناسبة إذا تغيرت حالته
//     if (updatedOrder.isOrderCompleted &&
//         !_completedOrders.any((o) => o.id == updatedOrder.id)) {
//       _assignedOrders.removeWhere((o) => o.id == updatedOrder.id);
//       _availableOrders.removeWhere((o) => o.id == updatedOrder.id);
//       _completedOrders.insert(0, updatedOrder);
//     } else if (updatedOrder.canPickUp &&
//                !_assignedOrders.any((o) => o.id == updatedOrder.id)) {
//       _availableOrders.removeWhere((o) => o.id == updatedOrder.id);
//       _completedOrders.removeWhere((o) => o.id == updatedOrder.id);
//       _assignedOrders.insert(0, updatedOrder);
//     }
//   }

//   // 🔄 تجديد جميع البيانات
//   Future<void> refreshAllData() async {
//     try {
//       print('🔄 تجديد جميع البيانات...');
//       _isLoading = true;
//       _error = null;
//       _safeNotifyListeners();

//       await Future.wait([
//         _loadDriverProfile(),
//         _loadAssignedOrders(),
//         _loadAvailableOrders(),
//         _loadCompletedOrders(),
//         _loadDriverStats(),
//         _loadDriverEarnings(),
//         _loadNotifications(),
//       ]);

//       print('✅ تم تجديد جميع البيانات');

//     } catch (e) {
//       print('❌ خطأ في تجديد البيانات: $e');
//       _error = 'فشل في تجديد البيانات: ${e.toString()}';
//     } finally {
//       _isLoading = false;
//       _safeNotifyListeners();
//     }
//   }

//   // 🔄 تجديد الطلبات فقط
//   Future<void> refreshOrders() async {
//     try {
//       print('🔄 تجديد الطلبات...');

//       await Future.wait([
//         _loadAssignedOrders(),
//         _loadAvailableOrders(),
//         _loadCompletedOrders(),
//       ]);

//       print('✅ تم تجديد الطلبات');
//     } catch (e) {
//       print('❌ خطأ في تجديد الطلبات: $e');
//     }
//   }

//   // 🔄 بدء Polling لتحديثات الطلبات
//   void _startOrdersPolling() {
//     print('🔄 بدء Polling لتحديثات الطلبات...');

//     _pollingTimer?.cancel();

//     _pollingTimer = Timer.periodic(const Duration(seconds: 30), (_) async {
//       if (!_isOnline) return;

//       try {
//         await refreshOrders();
//       } catch (e) {
//         print('⚠️ خطأ في Polling: $e');
//       }
//     });
//   }

//   // 🛑 إيقاف Polling
//   void stopPolling() {
//     _pollingTimer?.cancel();
//     _pollingTimer = null;
//     print('🛑 تم إيقاف Polling');
//   }

//   // 🔐 التحقق من خطأ المصادقة
//   bool _isAuthError(dynamic error) {
//     final errorString = error.toString().toLowerCase();
//     return errorString.contains('token') ||
//            errorString.contains('auth') ||
//            errorString.contains('مصادقة') ||
//            errorString.contains('صلاحية') ||
//            errorString.contains('unauthorized') ||
//            errorString.contains('401');
//   }

//   // 🔐 معالجة خطأ المصادقة
//   Future<void> _handleAuthError() async {
//     try {
//       print('🔐 معالجة خطأ المصادقة...');
//       await _authService.logout();
//       _resetProviderData();
//       print('✅ تم تسجيل الخروج ومسح البيانات');
//     } catch (e) {
//       print('❌ خطأ في معالجة المصادقة: $e');
//     }
//   }

//   // 🗑 إعادة تعيين بيانات Provider
//   void _resetProviderData() {
//     _driver = null;
//     _assignedOrders.clear();
//     _availableOrders.clear();
//     _completedOrders.clear();
//     _stats.clear();
//     _earnings.clear();
//     _notifications.clear();
//     _pendingNotifications.clear();
//     _isOnline = false;
//     _isInitialized = false;
//     _currentLocation = null;
//     _error = null;

//     stopPolling();
//     _ordersStream?.cancel();
//     _locationStream = null;

//     _safeNotifyListeners();
//   }

//   // 📤 دالة مساعدة لعرض إشعار نجاح
//   Future<void> _showSuccessNotification({
//     required String title,
//     required String body,
//   }) async {
//     try {
//       const androidDetails = AndroidNotificationDetails(
//         'success_channel',
//         'إشعارات النجاح',
//         channelDescription: 'إشعارات العمليات الناجحة',
//         importance: Importance.high,
//         priority: Priority.high,
//       );

//       const iosDetails = DarwinNotificationDetails();

//       final notificationDetails = NotificationDetails(
//         android: androidDetails,
//         iOS: iosDetails,
//       );

//       await flutterLocalNotificationsPlugin.show(
//         DateTime.now().millisecondsSinceEpoch % 100000,
//         title,
//         body,
//         notificationDetails,
//       );
//     } catch (e) {
//       print('❌ خطأ في عرض إشعار النجاح: $e');
//     }
//   }

//   // ==================== إدارة الإشعارات ====================

//   // 🔥 تهيئة Firebase Messaging
//   Future<void> _initializeFirebaseMessaging() async {
//     try {
//       print('🔥 تهيئة Firebase Messaging...');

//       // طلب الإذن
//       final settings = await _firebaseMessaging.requestPermission(
//         alert: true,
//         announcement: false,
//         badge: true,
//         carPlay: false,
//         criticalAlert: false,
//         provisional: false,
//         sound: true,
//       );

//       print('📱 حالة إذن الإشعارات: ${settings.authorizationStatus}');

//       // الحصول على التوكن
//       final token = await _firebaseMessaging.getToken();
//       if (token != null) {
//         print('🔑 FCM Token: ${token.substring(0, 20)}...');
//         await _saveFCMTokenToServer(token);
//       }

//       // استمع لإشعارات الواجهة الأمامية
//       FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

//       // استمع عند فتح التطبيق من الإشعار
//       FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

//       // التعامل مع الإشعار الأولي
//       final initialMessage = await _firebaseMessaging.getInitialMessage();
//       if (initialMessage != null) {
//         _handleInitialMessage(initialMessage);
//       }

//       // تحديث التوكن عند التغيير
//       _firebaseMessaging.onTokenRefresh.listen(_saveFCMTokenToServer);

//       print('✅ تم تهيئة FCM بنجاح');
//     } catch (e) {
//       print('❌ خطأ في تهيئة FCM: $e');
//     }
//   }

//   // 💾 حفظ FCM Token في السيرفر
//   Future<void> _saveFCMTokenToServer(String token) async {
//     try {
//       print('💾 حفظ FCM Token في السيرفر...');

//       // محاولة حفظ التوكن عبر API
//       await _apiService.post('/driver/update-token', body: {
//         'fcm_token': token,
//       });

//       print('✅ تم حفظ FCM Token');

//     } catch (e) {
//       print('❌ فشل في حفظ FCM Token: $e');
//     }
//   }

//   // 🔄 تحديث FCM Token إذا لزم
//   Future<void> _updateFCMTokenIfNeeded() async {
//     try {
//       if (_driver == null) return;

//       final currentToken = await _firebaseMessaging.getToken();
//       if (currentToken != null && _driver!.fcmToken != currentToken) {
//         await _saveFCMTokenToServer(currentToken);
//         _driver = _driver!.copyWith(fcmToken: currentToken);
//         print('🔄 تم تحديث FCM Token');
//       }
//     } catch (e) {
//       print('⚠️ خطأ في تحديث FCM Token: $e');
//     }
//   }

//   // 🔔 تهيئة الإشعارات المحلية
//   Future<void> _initializeLocalNotifications() async {
//     try {
//       print('🔔 تهيئة الإشعارات المحلية...');

//       const androidSettings = AndroidInitializationSettings('ic_notification');
//       const iosSettings = DarwinInitializationSettings(
//         requestAlertPermission: true,
//         requestBadgePermission: true,
//         requestSoundPermission: true,
//       );

//       const settings = InitializationSettings(
//         android: androidSettings,
//         iOS: iosSettings,
//       );

//       await flutterLocalNotificationsPlugin.initialize(
//         settings,
//         onDidReceiveNotificationResponse: (response) {
//           _handleNotificationTap(response.payload);
//         },
//       );

//       print('✅ تم تهيئة الإشعارات المحلية');
//     } catch (e) {
//       print('❌ خطأ في تهيئة الإشعارات المحلية: $e');
//     }
//   }

//   // 📨 معالجة رسالة الواجهة الأمامية
//   Future<void> _handleForegroundMessage(RemoteMessage message) async {
//     try {
//       print('📨 إشعار جديد في الواجهة الأمامية');

//       final data = message.data;
//       final type = data['type'] ?? 'general';

//       switch (type) {
//         case 'order_assigned':
//           await _handleOrderAssignedNotification(data);
//           break;

//         case 'order_updated':
//           await _handleOrderUpdatedNotification(data);
//           break;

//         case 'new_message':
//           await _handleNewMessageNotification(data);
//           break;

//         default:
//           await _showGeneralNotification(
//             title: message.notification?.title ?? 'إشعار جديد',
//             body: message.notification?.body ?? 'لديك إشعار جديد',
//             data: data,
//           );
//       }

//       // إضافة للإشعارات المعلقة
//       _addPendingNotification(message);

//     } catch (e) {
//       print('❌ خطأ في معالجة الإشعار: $e');
//     }
//   }

//   // 📦 معالجة إشعار تعيين طلب
//   Future<void> _handleOrderAssignedNotification(Map<String, dynamic> data) async {
//     try {
//       print('📦 معالجة إشعار تعيين طلب جديد');

//       final orderId = data['order_id'] ?? data['orderId'];
//       if (orderId == null) return;

//       // إشعار محلي
//       await _showAssignedOrderNotification(data);

//       // تحميل الطلب من السيرفر
//       await _loadOrderAndUpdateLists(orderId.toString());

//     } catch (e) {
//       print('❌ خطأ في معالجة إشعار التعيين: $e');
//     }
//   }

//   // 🔄 معالجة تحديث حالة الطلب
//   Future<void> _handleOrderUpdatedNotification(Map<String, dynamic> data) async {
//     try {
//       final orderId = data['order_id'] ?? data['orderId'];
//       if (orderId != null) {
//         await _loadOrderAndUpdateLists(orderId.toString());
//       }
//     } catch (e) {
//       print('❌ خطأ في تحديث حالة الطلب: $e');
//     }
//   }

//   // 💬 معالجة رسالة جديدة
//   Future<void> _handleNewMessageNotification(Map<String, dynamic> data) async {
//     await _showGeneralNotification(
//       title: data['sender_name'] ?? 'رسالة جديدة',
//       body: data['message'] ?? 'لديك رسالة جديدة',
//       data: data,
//     );
//   }

//   // 📱 معالجة فتح التطبيق من الإشعار
//   Future<void> _handleMessageOpenedApp(RemoteMessage message) async {
//     await _navigateFromNotification(message.data);
//   }

//   // 🏁 معالجة الإشعار الأولي
//   Future<void> _handleInitialMessage(RemoteMessage message) async {
//     await _navigateFromNotification(message.data);
//   }

//   // 🧭 التنقل بناءً على الإشعار
//   Future<void> _navigateFromNotification(Map<String, dynamic> data) async {
//     final type = data['type'];
//     final orderId = data['order_id'] ?? data['orderId'];

//     print('🧭 التنقل بناءً على الإشعار: type=$type, orderId=$orderId');

//     // هنا يمكنك إضافة منطق التنقل
//   }

//   // 👆 معالجة النقر على الإشعار
//   void _handleNotificationTap(String? payload) {
//     if (payload != null) {
//       try {
//         final data = jsonDecode(payload);
//         _navigateFromNotification(data);
//       } catch (e) {
//         print('❌ خطأ في معالجة payload: $e');
//       }
//     }
//   }

//   // 📤 عرض إشعار عام
//   Future<void> _showGeneralNotification({
//     required String title,
//     required String body,
//     required Map<String, dynamic> data,
//   }) async {
//     try {
//       const androidDetails = AndroidNotificationDetails(
//         'general_channel',
//         'إشعارات عامة',
//         channelDescription: 'إشعارات عامة من التطبيق',
//         importance: Importance.high,
//         priority: Priority.high,
//       );

//       const iosDetails = DarwinNotificationDetails();

//       final notificationDetails = NotificationDetails(
//         android: androidDetails,
//         iOS: iosDetails,
//       );

//       await flutterLocalNotificationsPlugin.show(
//         DateTime.now().millisecondsSinceEpoch % 100000,
//         title,
//         body,
//         notificationDetails,
//         payload: jsonEncode(data),
//       );
//     } catch (e) {
//       print('❌ خطأ في عرض الإشعار: $e');
//     }
//   }

//   // 🚚 عرض إشعار طلب مخصص
//   Future<void> _showAssignedOrderNotification(Map<String, dynamic> data) async {
//     try {
//       final orderNumber = data['order_number'] ?? 'N/A';
//       final fuelType = data['fuel_type'] ?? 'وقود';
//       final liters = data['liters'] ?? 0;
//       final address = data['address'] ?? 'موقع غير محدد';

//       const androidDetails = AndroidNotificationDetails(
//         'assigned_orders_channel',
//         'طلبات مُعيَّنة',
//         channelDescription: 'إشعارات الطلبات التي تم تعيينها لك',
//         importance: Importance.max,
//         priority: Priority.high,
//         ticker: 'طلب جديد مُعيَّن',
//       );

//       const iosDetails = DarwinNotificationDetails(
//         presentAlert: true,
//         presentBadge: true,
//         presentSound: true,
//       );

//       final notificationDetails = NotificationDetails(
//         android: androidDetails,
//         iOS: iosDetails,
//       );

//       await flutterLocalNotificationsPlugin.show(
//         DateTime.now().millisecondsSinceEpoch % 100000,
//         '🚗 طلب جديد مُعيَّن لك!',
//         '#$orderNumber\n$liters لتر $fuelType\n📍 $address',
//         notificationDetails,
//         payload: jsonEncode(data),
//       );

//     } catch (e) {
//       print('❌ خطأ في عرض إشعار الطلب: $e');
//     }
//   }

//   // 📋 تحميل الطلب وتحديث القوائم
//   Future<void> _loadOrderAndUpdateLists(String orderId) async {
//     try {
//       final order = await _driverRepository.getOrderDetails(orderId);

//       // تحديث القوائم المحلية
//       _updateOrderInLists(order);

//       // إشعار بتحديث البيانات
//       await refreshOrders();

//     } catch (e) {
//       print('❌ خطأ في تحميل الطلب: $e');
//     }
//   }

//   // 📝 إضافة إشعار معلق
//   void _addPendingNotification(RemoteMessage message) {
//     final notification = {
//       'id': DateTime.now().millisecondsSinceEpoch.toString(),
//       'type': message.data['type'] ?? 'general',
//       'title': message.notification?.title,
//       'body': message.notification?.body,
//       'data': message.data,
//       'timestamp': DateTime.now(),
//       'read': false,
//     };

//     _pendingNotifications.insert(0, notification);
//     _safeNotifyListeners();
//   }

//   // ✅ تحديد إشعار كمقروء
//   void markNotificationAsRead(String notificationId) {
//     final index = _pendingNotifications.indexWhere((n) => n['id'] == notificationId);
//     if (index != -1) {
//       _pendingNotifications[index]['read'] = true;
//       _safeNotifyListeners();
//     }
//   }

//   // 🗑 مسح الإشعارات المعلقة
//   void clearPendingNotifications() {
//     _pendingNotifications.clear();
//     _safeNotifyListeners();
//   }

//   // 📞 إرسال رسالة للعميل
//   Future<bool> sendMessageToCustomer({
//     required String orderId,
//     required String message,
//   }) async {
//     try {
//       await _driverRepository.sendMessage(
//         orderId: orderId,
//         message: message,
//       );
//       return true;
//     } catch (e) {
//       print('❌ فشل في إرسال الرسالة: $e');
//       return false;
//     }
//   }

//   // 📤 استدعاء آمن للمستمعين
//   void _safeNotifyListeners() {
//     if (hasListeners) {
//       notifyListeners();
//     }
//   }

//   // 🗑 التنظيف عند التدمير
//   @override
//   void dispose() {
//     stopPolling();
//     _ordersStream?.cancel();
//     _locationStream = null;
//     super.dispose();
//   }
// }

import 'dart:async';
import 'dart:convert';
import 'package:delivery_app/core/services/auth_service.dart';
import 'package:delivery_app/core/services/location_service.dart';
import 'package:flutter/material.dart';
import 'package:delivery_app/data/models/assigned_order_model.dart';
import 'package:delivery_app/data/models/driver_model.dart';
import 'package:delivery_app/data/repositories/driver_repository.dart';
import 'package:delivery_app/data/repositories/order_repository.dart';

class DriverProvider with ChangeNotifier {
  final DriverRepository _driverRepository;
  final OrderRepository? _orderRepository;

  DriverModel? _driver;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _error;
  bool _isOnline = false;

  // الطلبات المخصصة
  List<AssignedOrderModel> _assignedOrders = [];
  List<AssignedOrderModel> _activeOrders = [];
  List<AssignedOrderModel> _completedOrders = [];
  List<AssignedOrderModel> _availableOrders = [];

  // ✅ جلب القوائم
  List<AssignedOrderModel> get assignedOrders => _assignedOrders;
  List<AssignedOrderModel> get activeOrders => _activeOrders;
  List<AssignedOrderModel> get completedOrders => _completedOrders;
  List<AssignedOrderModel> get availableOrders => _availableOrders;

  DriverProvider({
    required DriverRepository driverRepository,
    OrderRepository? orderRepository,
    required LocationService locationService,
    required AuthService authService,
  })  : _driverRepository = driverRepository,
        _orderRepository = orderRepository;

  // ✅ Getters
  DriverModel? get driver => _driver;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get error => _error;
  bool get isOnline => _isOnline;
  bool get canAcceptOrders => isOnline && _driver?.isActive == true;

  // ✅ ✅ ✅ دالة معالجة الطلب المخصص الجديد
  Future<void> onNewAssignedOrder(Map<String, dynamic> notificationData) async {
    try {
      print('📨 معالجة طلب مخصص جديد: $notificationData');

      // استخراج بيانات الطلب من الإشعار
      final orderJson = notificationData['order'] ?? notificationData;
      AssignedOrderModel order;

      if (orderJson is String) {
        order = AssignedOrderModel.fromJson(jsonDecode(orderJson));
      } else if (orderJson is Map<String, dynamic>) {
        order = AssignedOrderModel.fromJson(orderJson);
      } else {
        throw Exception('تنسيق بيانات الطلب غير صالح');
      }

      // التحقق من أن الطلب مخصص للسائق الحالي
      if (order.driverId != _driver?.id) {
        print(
            '⚠️ هذا الطلب ليس لك (driverId: ${order.driverId}, yourId: ${_driver?.id})');
        return;
      }

      // إضافة الطلب للقائمة النشطة
      _activeOrders.insert(0, order);

      // إرسال إشعار محلي
      await _showLocalNotification(order);

      // تحديث الـ UI
      _safeNotifyListeners();

      print('✅ تمت معالجة الطلب المخصص بنجاح: ${order.orderNumber}');
    } catch (e) {
      print('❌ خطأ في معالجة الطلب المخصص: $e');
      _error = 'فشل في معالجة الطلب المخصص: $e';
      _safeNotifyListeners();
    }
  }

  // ✅ ✅ ✅ نسخة بديلة من الدالة تأخذ AssignedOrderModel مباشرة
  Future<void> onNewAssignedOrderReceived(AssignedOrderModel order) async {
    try {
      print('📨 استلام طلب مخصص مباشر: ${order.orderNumber}');

      // التحقق من أن الطلب مخصص للسائق الحالي
      if (order.driverId != _driver?.id) {
        print(
            '⚠️ هذا الطلب ليس لك (driverId: ${order.driverId}, yourId: ${_driver?.id})');
        return;
      }

      // إضافة الطلب للقائمة النشطة
      _activeOrders.insert(0, order);

      // إرسال إشعار محلي
      await _showLocalNotification(order);

      // تحديث الـ UI
      _safeNotifyListeners();

      print('✅ تمت معالجة الطلب المباشر بنجاح: ${order.orderNumber}');
    } catch (e) {
      print('❌ خطأ في معالجة الطلب المباشر: $e');
      _error = 'فشل في معالجة الطلب: $e';
      _safeNotifyListeners();
    }
  }

  // ✅ إظهار إشعار محلي
  Future<void> _showLocalNotification(AssignedOrderModel order) async {
    try {
      // يمكن استخدام flutter_local_notifications هنا
      print('🔔 إشعار: طلب جديد مخصص لك #${order.orderNumber}');
      // أو إظهار Snackbar إذا كان التطبيق مفتوح
    } catch (e) {
      print('❌ خطأ في إظهار الإشعار المحلي: $e');
    }
  }

  // ✅ جلب الطلبات المخصصة من السيرفر
  Future<void> loadAssignedOrders() async {
    if (_driver == null) return;

    _isLoading = true;
    _safeNotifyListeners();

    try {
      final orders = await _driverRepository.getAssignedOrders();
      _assignedOrders = orders;

      // تصنيف الطلبات
      _activeOrders = orders
          .where((order) =>
              order.status == 'assigned_to_driver' ||
              order.status == 'picked_up' ||
              order.status == 'in_transit')
          .toList();

      _completedOrders = orders
          .where((order) =>
              order.status == 'delivered' || order.status == 'completed')
          .toList();

      _error = null;
    } catch (e) {
      _error = 'فشل في تحميل الطلبات المخصصة: $e';
    } finally {
      _isLoading = false;
      _safeNotifyListeners();
    }
  }

  // ✅ جلب الطلبات المتاحة
  Future<void> loadAvailableOrders() async {
    if (_driver == null) return;

    _isLoading = true;
    _safeNotifyListeners();

    try {
      final orders = await _driverRepository.getAvailableOrders();
      _availableOrders = orders;
      _error = null;
    } catch (e) {
      _error = 'فشل في تحميل الطلبات المتاحة: $e';
    } finally {
      _isLoading = false;
      _safeNotifyListeners();
    }
  }

  // ✅ قبول طلب متاح
  Future<bool> acceptAvailableOrder(AssignedOrderModel order) async {
    try {
      final acceptedOrder = await _driverRepository.acceptAvailableOrder(order);

      // نقل الطلب من المتاحة للنشطة
      _availableOrders.removeWhere((o) => o.id == order.id);
      _activeOrders.insert(0, acceptedOrder);

      _safeNotifyListeners();
      return true;
    } catch (e) {
      _error = 'فشل في قبول الطلب: $e';
      _safeNotifyListeners();
      return false;
    }
  }

  // ✅ تحديث حالة الطلب
  Future<bool> updateOrderStatus({
    required String orderId,
    required String status,
    String? note,
    double? lat,
    double? lng,
  }) async {
    try {
      final updatedOrder = await _driverRepository.updateOrderStatus(
        orderId: orderId,
        status: status,
        note: note,
        lat: lat,
        lng: lng,
      );

      // تحديث الطلب في القائمة النشطة
      final index = _activeOrders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _activeOrders[index] = updatedOrder;
      }

      // إذا تم التسليم، نقل للنشطة للمكتملة
      if (status == 'delivered' || status == 'completed') {
        final order = _activeOrders.firstWhere((o) => o.id == orderId);
        _activeOrders.removeWhere((o) => o.id == orderId);
        _completedOrders.insert(0, order);
      }

      _safeNotifyListeners();
      return true;
    } catch (e) {
      _error = 'فشل في تحديث حالة الطلب: $e';
      _safeNotifyListeners();
      return false;
    }
  }

  // ✅ البحث في الطلبات
  List<AssignedOrderModel> searchOrders(String query) {
    if (query.isEmpty) return _activeOrders;

    return _activeOrders.where((order) {
      return order.orderNumber.contains(query) ||
          order.customerName.contains(query) ||
          order.customerPhone.contains(query) ||
          order.deliveryLocation.address.contains(query);
    }).toList();
  }

  // ✅ الحصول على إحصائيات الطلبات
  Map<String, int> get orderStats {
    return {
      'active': _activeOrders.length,
      'completed': _completedOrders.length,
      'available': _availableOrders.length,
      'total': _activeOrders.length + _completedOrders.length,
    };
  }

  // ✅ حذف طلب (للإلغاء)
  Future<void> removeOrder(String orderId) async {
    _activeOrders.removeWhere((order) => order.id == orderId);
    _assignedOrders.removeWhere((order) => order.id == orderId);
    _safeNotifyListeners();
  }

  // ✅ إضافة طلب جديد (للاختبار)
  void addMockOrder(AssignedOrderModel order) {
    _activeOrders.insert(0, order);
    _safeNotifyListeners();
  }

  // ✅ مسح قائمة الطلبات
  void clearOrders() {
    _assignedOrders.clear();
    _activeOrders.clear();
    _completedOrders.clear();
    _availableOrders.clear();
    _safeNotifyListeners();
  }

  // ✅ تحديث طلب معين
  void updateOrder(AssignedOrderModel updatedOrder) {
    final index = _activeOrders.indexWhere((o) => o.id == updatedOrder.id);
    if (index != -1) {
      _activeOrders[index] = updatedOrder;
      _safeNotifyListeners();
    }
  }

  Future<void> initializeDriver() async {
    if (_isInitialized) return;

    _isLoading = true;
    notifyListeners();

    try {
      _driver = await _driverRepository.getDriverProfile();
      _isOnline = _driver?.isOnline ?? false;

      _isInitialized = true;
      _error = null;

      print('✅ Driver initialized successfully');
    } catch (e) {
      _error = 'فشل في تحميل بيانات السائق';
      print('❌ initializeDriver error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ تحديث حالة الاتصال
  Future<void> updateOnlineStatus(bool online) async {
    try {
      await _driverRepository.updateOnlineStatus(online);
      _isOnline = online;
      _safeNotifyListeners();
    } catch (e) {
      _error = 'فشل في تحديث حالة الاتصال: $e';
      throw e;
    }
  }

  // ✅ تحديث الموقع
  Future<void> updateLocation(double lat, double lng, String address) async {
    try {
      await _driverRepository.updateLocation(
        lat: lat,
        lng: lng,
        address: address,
      );
      if (_driver != null) {
        _driver = _driver!.updateLocation(lat, lng, address);
      }
      _safeNotifyListeners();
    } catch (e) {
      _error = 'فشل في تحديث الموقع: $e';
      throw e;
    }
  }

  // ✅ تحديث بيانات السائق
  Future<void> updateProfile(Map<String, dynamic> updates) async {
    try {
      _driver = await _driverRepository.updateProfile(updates);
      _safeNotifyListeners();
    } catch (e) {
      _error = 'فشل في تحديث البيانات: $e';
      throw e;
    }
  }

  // ✅ رفع صورة السائق
  Future<String> uploadProfileImage(String imagePath) async {
    try {
      final imageUrl = await _driverRepository.uploadProfileImage(imagePath);
      if (_driver != null) {
        _driver = _driver!.copyWith(profileImage: imageUrl);
      }
      _safeNotifyListeners();
      return imageUrl;
    } catch (e) {
      _error = 'فشل في رفع الصورة: $e';
      throw e;
    }
  }

  // ✅ جلب أرباح السائق
  Future<Map<String, dynamic>> getEarnings() async {
    try {
      return await _driverRepository.getEarnings();
    } catch (e) {
      _error = 'فشل في تحميل الأرباح: $e';
      throw e;
    }
  }

  // ✅ جلب إحصائيات السائق
  Future<Map<String, dynamic>> getStats() async {
    try {
      return await _driverRepository.getStats();
    } catch (e) {
      _error = 'فشل في تحميل الإحصائيات: $e';
      throw e;
    }
  }

  // ✅ جلب إشعارات السائق
  Future<List<Map<String, dynamic>>> getNotifications() async {
    try {
      return await _driverRepository.getNotifications();
    } catch (e) {
      _error = 'فشل في تحميل الإشعارات: $e';
      throw e;
    }
  }

  // ✅ جلب أداء السائق
  Future<Map<String, dynamic>> getPerformance() async {
    try {
      return await _driverRepository.getPerformance();
    } catch (e) {
      _error = 'فشل في تحميل بيانات الأداء: $e';
      throw e;
    }
  }

  // ✅ إرسال رسالة للعميل
  Future<void> sendMessage({
    required String orderId,
    required String message,
    String? customerId,
  }) async {
    try {
      await _driverRepository.sendMessage(
        orderId: orderId,
        message: message,
        customerId: customerId,
      );
    } catch (e) {
      _error = 'فشل في إرسال الرسالة: $e';
      throw e;
    }
  }

  Future<void> refreshAllData() async {
    try {
      await Future.wait([
        loadAssignedOrders(),
        loadAvailableOrders(),
      ]);
      _error = null;
    } catch (e) {
      _error = 'فشل في تجديد البيانات';
    }
  }

  // ✅ إعادة تعيين Provider
  void reset() {
    _driver = null;
    _isLoading = false;
    _isInitialized = false;
    _error = null;
    _isOnline = false;
    _assignedOrders.clear();
    _activeOrders.clear();
    _completedOrders.clear();
    _availableOrders.clear();
    _safeNotifyListeners();
  }

  // ✅ مسح الخطأ
  void clearError() {
    _error = null;
    _safeNotifyListeners();
  }

  // ✅ دالة إشعارات آمنة
  void _safeNotifyListeners() {
    if (hasListeners) {
      notifyListeners();
    }
  }
}
