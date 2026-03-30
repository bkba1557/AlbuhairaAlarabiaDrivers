// lib/core/constants/app_constants.dart

import 'dart:ui';
import 'package:flutter/material.dart';

class AppConstants {
  // ✅ معلومات التطبيق الأساسية
  static const String appName = 'تطبيق السائق';
  static const String appVersion = '1.0.0';
  static const String companyName = 'شركة التوصيل';

  // ✅ ألوان التطبيق
  static const Color primaryColor = Colors.blue; // أخضر داكن
  static const Color secondaryColor = Color(0xFF1976D2); // أزرق
  static const Color accentColor = Color(0xFFFFA000); // برتقالي
  static const Color backgroundColor = Color(0xFFF5F5F5); // خلفية فاتحة
  static const Color surfaceColor = Color(0xFFFFFFFF); // أسطح
  static const Color errorColor = Color(0xFFD32F2F); // أحضر خطأ
  static const Color successColor = Colors.blue;
  static const Color warningColor = Color(0xFFF57C00); // برتقالي تحذير
  static const Color infoColor = Color(0xFF1976D2); // أزرق معلومات

  // ✅ ألوان النص
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textDisabled = Color(0xFF9E9E9E);

  // ✅ ألوان الحالة
  static const Color onlineColor = Colors.blue;
  static const Color offlineColor = Color(0xFF9E9E9E);
  static const Color busyColor = Color(0xFFFF9800);

  // ✅ نص التطبيق - السائق
  static const String driver = 'سائق';
  static const String online = 'متصل';
  static const String offline = 'غير متصل';
  static const String busy = 'مشغول';
  static const String acceptOrder = 'قبول الطلب';
  static const String rejectOrder = 'رفض الطلب';
  static const String viewDetails = 'عرض التفاصيل';
  static const String startDelivery = 'بدء التوصيل';
  static const String completeDelivery = 'إنهاء التوصيل';
  static const String cancelDelivery = 'إلغاء التوصيل';

  // ✅ نص التطبيق - الطلبات
  static const String newOrder = 'طلب جديد';
  static const String pendingOrder = 'قيد الانتظار';
  static const String inProgressOrder = 'قيد التنفيذ';
  static const String completedOrder = 'مكتمل';
  static const String cancelledOrder = 'ملغي';

  // ✅ أحجام النص
  static const double textSmall = 12.0;
  static const double textMedium = 14.0;
  static const double textLarge = 16.0;
  static const double textXLarge = 18.0;
  static const double textXXLarge = 20.0;

  // ✅ مسافات وحواف
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;

  // ✅ أحجام الأزرار
  static const double buttonHeight = 48.0;
  static const double buttonBorderRadius = 12.0;

  // ✅ أوقات التنفيذ
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration apiTimeout = Duration(seconds: 30);

  // ✅ إعدادات الخريطة
  static const double defaultMapZoom = 15.0;
  static const double driverMarkerZoom = 17.0;
  static const Duration locationUpdateInterval = Duration(seconds: 10);

  // ✅ حدود التطبيق
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const int maxAddressLength = 200;
  static const int maxNoteLength = 500;
}

// lib/core/constants/api_endpoints.dart

class ApiEndpoints {
  // ✅ عنوان السيرفر الأساسي
  static const String baseUrl =
      'https://back-end-2222222222222222222.onrender.com/api';
  // للإنتاج استبدلي بـ:
  // static const String baseUrl = 'https://your-domain.com/api';

  // ✅ نقاط نهاية المصادقة
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String verifyPhone = '/auth/verify-phone';
  static const String resendVerification = '/auth/resend-verification';
  static const String completeProfile = '/auth/complete-profile';
  static const String uploadDocuments = '/auth/upload-documents';
  static const String getProfile = '/auth/profile';
  static const String updateProfile = '/auth/update-profile';
  static const String logout = '/auth/logout';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  // ✅ نقاط نهاية السائق
  static const String driverDashboard = '/driver/dashboard';
  static const String updateDriverLocation = '/driver/location';
  static const String acceptOrder = '/driver/accept-order';
  static const String updateOrderStatus = '/driver/order-status';
  static const String driverEarnings = '/driver/earnings';
  static const String driverStatistics = '/driver/statistics';

  // ✅ نقاط نهاية الطلبات
  static const String createOrder = '/orders';
  static const String createFuelOrder = '/orders/fuel';
  static const String createProductOrder = '/orders/product';
  static const String getOrders = '/orders';
  static const String getOrderDetails = '/orders'; // + /:orderId
  // static const String updateOrderStatus = '/orders'; // + /:orderId/status
  static const String setOrderPrice = '/orders'; // + /:orderId/price
  static const String assignDriver = '/orders'; // + /:orderId/assign-driver
  static const String updateOrderTracking = '/orders'; // + /:orderId/tracking

  // ✅ نقاط نهاية البحث عن الطلبات
  static String getAvailableOrders({String? type}) {
    if (type == 'fuel') {
      return '/orders/fuel?status=ready_for_delivery';
    } else if (type == 'product') {
      return '/orders/product?status=ready_for_delivery';
    }
    return '/orders?status=ready_for_delivery';
  }

  static String getActiveOrders({String? type}) {
    if (type == 'fuel') {
      return '/orders/fuel?status=assigned_to_driver,on_the_way,fueling';
    } else if (type == 'product') {
      return '/orders/product?status=assigned_to_driver,picked_up,in_transit';
    }
    return '/orders?status=assigned_to_driver,picked_up,in_transit';
  }

  // ✅ نقاط نهاية المحادثات
  static const String getChats = '/chat';
  static const String createChat = '/chat'; // + /:orderType/:orderId
  static const String getMessages = '/chat'; // + /:chatId/messages
  static const String sendMessage = '/chat'; // + /:chatId/messages
  static const String startCall = '/chat'; // + /:chatId/call
  static const String deleteChat = '/chat'; // + /:chatId

  // ✅ نقاط نهاية المدفوعات والأرباح
  static const String getPayments = '/payments';
  static const String uploadPaymentProof =
      '/payments'; // + /:orderType/:orderId/upload-proof
  static const String verifyPayment = '/payments'; // + /:paymentId/verify
  static const String driverPayments = '/driver/payments';
  static const String earningsReport = '/driver/earnings/report';

  // ✅ نقاط نهاية العناوين
  static const String getAddresses = '/addresses';
  static const String createAddress = '/addresses';
  static const String updateAddress = '/addresses'; // + /:addressId
  static const String deleteAddress = '/addresses'; // + /:addressId
  static const String setDefaultAddress =
      '/addresses'; // + /:addressId/set-default

  // ✅ نقاط نهاية المنتجات
  static const String getProducts = '/products';
  static const String getProductDetails = '/products'; // + /:productId
  // static const String createProductOrder = '/products/order';

  // ✅ نقاط نهاية الشركات
  static const String getCompanies = '/companies';
  static const String getCompanyDetails = '/companies'; // + /:companyId
  static const String getCompanyProducts =
      '/companies'; // + /:companyId/products

  // ✅ نقاط نهاية التقييمات
  static const String createRating = '/ratings';
  static const String getRatings = '/ratings';
  static const String driverRatings = '/driver/ratings';

  // ✅ نقاط نهاية الإشعارات
  static const String getNotifications = '/notifications';
  static const String markNotificationRead =
      '/notifications'; // + /:notificationId/read
  static const String deleteNotification =
      '/notifications'; // + /:notificationId

  // ✅ نقاط نهاية النظام
  static const String healthCheck = '/health';
  static const String appConfig = '/config';
  static const String systemSettings = '/admin/system-settings';

  // ✅ دوال مساعدة لبناء URLs ديناميكية
  static String buildOrderDetailsUrl(String orderId, {String? type}) {
    if (type == 'fuel') {
      return '/orders/fuel/$orderId';
    } else if (type == 'product') {
      return '/orders/product/$orderId';
    }
    return '/orders/$orderId';
  }

  static String buildOrderStatusUrl(String orderId, {String? type}) {
    if (type == 'fuel') {
      return '/orders/fuel/$orderId/status';
    } else if (type == 'product') {
      return '/orders/product/$orderId/status';
    }
    return '/orders/$orderId/status';
  }

  static String buildChatMessagesUrl(String chatId) {
    return '/chat/$chatId/messages';
  }

  static String buildAddressUrl(String addressId) {
    return '/addresses/$addressId';
  }
}
