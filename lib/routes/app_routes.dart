// lib/core/routes/app_routes.dart
abstract class AppRoutes {


  
  // الشاشات الأساسية
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String verifyPhone = '/verify-phone';
  static const String completeProfile = '/complete-profile';
  
  // الشاشات الرئيسية
  static const String home = '/home';
  static const String orders = '/orders';
  static const String availableOrders = '/available-orders';
  static const String activeOrders = '/active-orders';
  static const String earnings = '/earnings';
  static const String profile = '/profile';
  
  // شاشات الطلبات
  static const String orderDetails = '/order-details';
  static const String orderTracking = '/order-tracking';
  static const String deliveryProof = '/delivery-proof';
  static const String orderMap = '/order-map';
  
  // الشاشات الاجتماعية
  static const String chatList = '/chat-list';
  static const String chat = '/chat';
  static const String call = '/call';
  
  // شاشات الإعدادات
  static const String settings = '/settings';
  static const String vehicleSettings = '/vehicle-settings';
  static const String notificationSettings = '/notification-settings';
  static const String help = '/help';
  static const String documents = '/documents';
  
  // شاشات الدعم
  static const String chatSupport = '/chat-support';
  static const String reportProblem = '/report-problem';
}

class RouteArguments {
  static const String order = 'order';
  static const String chat = 'chat';
  static const String call = 'call';
  static const String orderId = 'orderId';
  static const String chatId = 'chatId';

  
}

