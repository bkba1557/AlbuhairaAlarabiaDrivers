// lib/core/constants/route_names.dart
class RouteNames {
  // الشاشات العامة
  static const String splash = 'splash';
  static const String login = 'login';
  static const String register = 'register';
  static const String verifyPhone = 'verify_phone';
  static const String completeProfile = 'complete_profile';
  
  // شاشات السائق الرئيسية
  static const String driverHome = 'driver_home';
  static const String driverOrders = 'driver_orders';
  static const String driverAvailableOrders = 'driver_available_orders';
  static const String driverActiveOrders = 'driver_active_orders';
  static const String driverEarnings = 'driver_earnings';
  static const String driverProfile = 'driver_profile';
  
  // شاشات تفاصيل الطلبات
  static const String orderDetails = 'order_details';
  static const String orderTracking = 'order_tracking';
  static const String deliveryProof = 'delivery_proof';
  static const String orderMap = 'order_map';
  
  // شاشات المحادثات
  static const String chatList = 'chat_list';
  static const String chatScreen = 'chat_screen';
  static const String callScreen = 'call_screen';
  
  // شاشات الإعدادات
  static const String settings = 'settings';
  static const String vehicleSettings = 'vehicle_settings';
  static const String notificationSettings = 'notification_settings';
  static const String helpScreen = 'help_screen';
  static const String documentUpload = 'document_upload';
  
  // الحصول على اسم المسار بالعربية
  static String getRouteName(String route) {
    switch (route) {
      case driverHome:
        return 'الرئيسية';
      case driverOrders:
        return 'الطلبات';
      case driverAvailableOrders:
        return 'الطلبات المتاحة';
      case driverActiveOrders:
        return 'الطلبات النشطة';
      case driverEarnings:
        return 'الأرباح';
      case driverProfile:
        return 'الملف الشخصي';
      case orderDetails:
        return 'تفاصيل الطلب';
      case orderTracking:
        return 'تتبع الطلب';
      case deliveryProof:
        return 'إثبات التسليم';
      case orderMap:
        return 'خريطة الطلب';
      case chatList:
        return 'المحادثات';
      case chatScreen:
        return 'الدردشة';
      case callScreen:
        return 'مكالمة';
      case settings:
        return 'الإعدادات';
      case vehicleSettings:
        return 'إعدادات المركبة';
      case notificationSettings:
        return 'إشعارات';
      case helpScreen:
        return 'المساعدة';
      case documentUpload:
        return 'المستندات';
      default:
        return 'التطبيق';
    }
  }
}