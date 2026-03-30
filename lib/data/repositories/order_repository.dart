import 'package:delivery_app/core/services/api_service.dart';
import 'package:delivery_app/data/models/location_model.dart';
import 'package:delivery_app/data/models/order_model.dart';
import 'package:delivery_app/data/models/assigned_order_model.dart';

class OrderRepository {
  final ApiService _apiService = ApiService();

  // ✅ جلب تفاصيل طلب عام (للعرض فقط)
  Future<AssignedOrderModel> getOrderDetails(String orderId) async {
    try {
      final response = await _apiService.get('/orders/$orderId');
      
      if (response['success'] == true) {
        return AssignedOrderModel.fromJson(response['order'] ?? response['data'] ?? response);
      }
      
      throw Exception(response['error'] ?? 'فشل في تحميل تفاصيل الطلب');
    } catch (e) {
      throw Exception('فشل في تحميل تفاصيل الطلب: $e');
    }
  }

  // 🚚 جلب تفاصيل طلب مخصص للسائق (بيانات كاملة)
  Future<AssignedOrderModel> getAssignedOrderDetails(String orderId) async {
    try {
      final response = await _apiService.get('/driver/orders/$orderId/details');
      
      if (response['success'] == true) {
        return AssignedOrderModel.fromJson(response['data'] ?? response['order'] ?? response);
      }
      
      throw Exception(response['error'] ?? 'فشل في تحميل تفاصيل الطلب المخصص');
    } catch (e) {
      throw Exception('فشل في تحميل تفاصيل الطلب المخصص: $e');
    }
  }

  // 📋 جلب طلبات السائق حسب الحالة
  Future<List<AssignedOrderModel>> getDriverOrders({
    String status = 'active',
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _apiService.get(
        '/driver/orders?status=$status&page=$page&limit=$limit'
      );
      
      if (response['success'] == true) {
        final ordersData = response['data']?['orders'] ?? response['orders'] ?? [];
        return (ordersData as List)
            .map((order) => AssignedOrderModel.fromJson(order))
            .toList();
      }
      
      throw Exception(response['error'] ?? 'فشل في تحميل الطلبات');
    } catch (e) {
      throw Exception('فشل في تحميل الطلبات: $e');
    }
  }

  // 🔄 تحديث تتبع الطلب (للسائق)
  Future<void> updateOrderTracking({
    required String orderId,
    required String status,
    required LocationModel location,
    required String note,
  }) async {
    try {
      final response = await _apiService.patch(
        '/driver/orders/$orderId/tracking', 
        body: {
          'status': status,
          'location': location.toJson(),
          'note': note,
        }
      );

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'فشل في تحديث التتبع');
      }
    } catch (e) {
      throw Exception('فشل في تحديث التتبع: $e');
    }
  }

  // ✅ تحديث حالة الطلب (للسائق)
  Future<AssignedOrderModel> updateOrderStatus({
    required String orderId,
    required String status,
    String? note,
    LocationModel? location,
  }) async {
    try {
      final body = {
        'status': status,
        'note': note,
        if (location != null) 'location': location.toJson(),
      };

      final response = await _apiService.patch(
        '/driver/orders/$orderId/status', 
        body: body
      );

      if (response['success'] == true) {
        return AssignedOrderModel.fromJson(response['data'] ?? response);
      }
      
      throw Exception(response['error'] ?? 'فشل في تحديث حالة الطلب');
    } catch (e) {
      throw Exception('فشل في تحديث حالة الطلب: $e');
    }
  }

  // 🚚 قبول الطلب (للسائق)
  Future<AssignedOrderModel> acceptOrder(String orderId) async {
    try {
      final response = await _apiService.post(
        '/driver/orders/$orderId/accept', 
        body: {'orderId': orderId}
      );

      if (response['success'] == true) {
        return AssignedOrderModel.fromJson(response['data'] ?? response);
      }
      
      throw Exception(response['error'] ?? 'فشل في قبول الطلب');
    } catch (e) {
      throw Exception('فشل في قبول الطلب: $e');
    }
  }

  // 📍 تحديث موقع السائق
  Future<void> updateDriverLocation({
    required double lat,
    required double lng,
    required String address,
  }) async {
    try {
      final response = await _apiService.post(
        '/driver/location', 
        body: {
          'lat': lat,
          'lng': lng,
          'address': address,
        }
      );

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'فشل في تحديث الموقع');
      }
    } catch (e) {
      throw Exception('فشل في تحديث الموقع: $e');
    }
  }

  // ✅ تم الاستلام (للسائق)
  Future<AssignedOrderModel> pickUpOrder(String orderId, {LocationModel? location}) async {
    try {
      final body = {
        'orderId': orderId,
        if (location != null) 'location': location.toJson(),
      };

      final response = await _apiService.patch(
        '/driver/orders/$orderId/pickup', 
        body: body
      );

      if (response['success'] == true) {
        return AssignedOrderModel.fromJson(response['data'] ?? response);
      }
      
      throw Exception(response['error'] ?? 'فشل في تحديث حالة الاستلام');
    } catch (e) {
      throw Exception('فشل في تحديث حالة الاستلام: $e');
    }
  }

  // 🎯 تم التسليم (للسائق)
  Future<AssignedOrderModel> deliverOrder(String orderId, String deliveryCode, {LocationModel? location}) async {
    try {
      final body = {
        'orderId': orderId,
        'deliveryCode': deliveryCode,
        if (location != null) 'location': location.toJson(),
      };

      final response = await _apiService.patch(
        '/driver/orders/$orderId/deliver', 
        body: body
      );

      if (response['success'] == true) {
        return AssignedOrderModel.fromJson(response['data'] ?? response);
      }
      
      throw Exception(response['error'] ?? 'فشل في تحديث حالة التسليم');
    } catch (e) {
      throw Exception('فشل في تحديث حالة التسليم: $e');
    }
  }

  // 📸 رفع إثبات التسليم
  Future<void> submitDeliveryProof({
    required String orderId,
    required String imagePath,
    required String deliveryCode,
  }) async {
    try {
      final response = await _apiService.post(
        '/driver/orders/$orderId/delivery-proof', 
        body: {
          'image': imagePath,
          'deliveryCode': deliveryCode,
        }
      );

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'فشل في رفع إثبات التسليم');
      }
    } catch (e) {
      throw Exception('فشل في رفع إثبات التسليم: $e');
    }
  }

  // ⚡ تحديث حالة الاتصال (أونلاين/أوفلاين)
  Future<void> updateOnlineStatus(bool isOnline) async {
    try {
      final response = await _apiService.post(
        '/driver/status/online', 
        body: {'isOnline': isOnline}
      );

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'فشل في تحديث حالة الاتصال');
      }
    } catch (e) {
      throw Exception('فشل في تحديث حالة الاتصال: $e');
    }
  }

  // 📊 جلب إحصائيات السائق
  Future<Map<String, dynamic>> getDriverStats() async {
    try {
      final response = await _apiService.get('/driver/stats');
      
      if (response['success'] == true) {
        return response['data'] ?? {};
      }
      
      throw Exception(response['error'] ?? 'فشل في تحميل الإحصائيات');
    } catch (e) {
      throw Exception('فشل في تحميل الإحصائيات: $e');
    }
  }

  // 💰 جلب أرباح السائق
  Future<Map<String, dynamic>> getDriverEarnings({String period = 'monthly'}) async {
    try {
      final response = await _apiService.get('/driver/earnings?period=$period');
      
      if (response['success'] == true) {
        return response['data'] ?? {};
      }
      
      throw Exception(response['error'] ?? 'فشل في تحميل بيانات الأرباح');
    } catch (e) {
      throw Exception('فشل في تحميل بيانات الأرباح: $e');
    }
  }

  // 🔔 جلب إشعارات السائق
  Future<List<Map<String, dynamic>>> getDriverNotifications() async {
    try {
      final response = await _apiService.get('/driver/notifications');
      
      if (response['success'] == true) {
        return (response['data']?['notifications'] ?? [])
            .map<Map<String, dynamic>>((notif) => 
                Map<String, dynamic>.from(notif ?? {}))
            .toList();
      }
      
      throw Exception(response['error'] ?? 'فشل في تحميل الإشعارات');
    } catch (e) {
      throw Exception('فشل في تحميل الإشعارات: $e');
    }
  }

  // 🚗 جلب الطلبات المتاحة لقبولها
  Future<List<AssignedOrderModel>> getAvailableOrders() async {
    try {
      final response = await _apiService.get('/driver/orders/available');
      
      if (response['success'] == true) {
        final ordersData = response['data']?['orders'] ?? response['orders'] ?? [];
        return (ordersData as List)
            .map((order) => AssignedOrderModel.fromJson(order))
            .toList();
      }
      
      throw Exception(response['error'] ?? 'فشل في تحميل الطلبات المتاحة');
    } catch (e) {
      throw Exception('فشل في تحميل الطلبات المتاحة: $e');
    }
  }

  // 📞 إرسال رسالة للعميل
  Future<void> sendMessageToCustomer({
    required String orderId,
    required String message,
  }) async {
    try {
      final response = await _apiService.post(
        '/driver/messages', 
        body: {
          'orderId': orderId,
          'message': message,
        }
      );

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'فشل في إرسال الرسالة');
      }
    } catch (e) {
      throw Exception('فشل في إرسال الرسالة: $e');
    }
  }

  // 📋 جلب طلبات العميل
  Future<List<AssignedOrderModel>> getCustomerOrders({
    String? status,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      String endpoint = '/customer/orders?page=$page&limit=$limit';
      if (status != null) {
        endpoint += '&status=$status';
      }

      final response = await _apiService.get(endpoint);
      
      if (response['success'] == true) {
        final ordersData = response['data']?['orders'] ?? response['orders'] ?? [];
        return (ordersData as List)
            .map((order) => AssignedOrderModel.fromJson(order))
            .toList();
      }
      
      throw Exception(response['error'] ?? 'فشل في تحميل الطلبات');
    } catch (e) {
      throw Exception('فشل في تحميل الطلبات: $e');
    }
  }

  // 🆕 إنشاء طلب جديد (للعميل)
  Future<AssignedOrderModel> createOrder(Map<String, dynamic> orderData) async {
    try {
      final response = await _apiService.post(
        '/customer/orders', 
        body: orderData
      );

      if (response['success'] == true) {
        return AssignedOrderModel.fromJson(response['data'] ?? response['order'] ?? response);
      }
      
      throw Exception(response['error'] ?? 'فشل في إنشاء الطلب');
    } catch (e) {
      throw Exception('فشل في إنشاء الطلب: $e');
    }
  }

  // ❌ إلغاء طلب (للعميل)
  Future<void> cancelOrder(String orderId, {String? reason}) async {
    try {
      final body = {'orderId': orderId};
      if (reason != null) {
        body['reason'] = reason;
      }

      final response = await _apiService.patch(
        '/customer/orders/$orderId/cancel', 
        body: body
      );

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'فشل في إلغاء الطلب');
      }
    } catch (e) {
      throw Exception('فشل في إلغاء الطلب: $e');
    }
  }

  // 💳 رفع إثبات الدفع (للعميل)
  Future<void> uploadPaymentProof(String orderId, Map<String, dynamic> paymentData) async {
    try {
      final response = await _apiService.post(
        '/customer/orders/$orderId/payment', 
        body: paymentData
      );

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'فشل في رفع إثبات الدفع');
      }
    } catch (e) {
      throw Exception('فشل في رفع إثبات الدفع: $e');
    }
  }

  // ⭐ تقييم الطلب (للعميل)
  Future<void> rateOrder(String orderId, double rating, {String? comment}) async {
    try {
      final body = {
        'orderId': orderId,
        'rating': rating,
        if (comment != null) 'comment': comment,
      };

      final response = await _apiService.post(
        '/customer/orders/$orderId/rate', 
        body: body
      );

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'فشل في إرسال التقييم');
      }
    } catch (e) {
      throw Exception('فشل في إرسال التقييم: $e');
    }
  }

  // 📊 جلب إحصائيات الطلبات (للإدمن)
  Future<Map<String, dynamic>> getAdminStats() async {
    try {
      final response = await _apiService.get('/admin/orders/stats');
      
      if (response['success'] == true) {
        return response['data'] ?? {};
      }
      
      throw Exception(response['error'] ?? 'فشل في تحميل إحصائيات الطلبات');
    } catch (e) {
      throw Exception('فشل في تحميل إحصائيات الطلبات: $e');
    }
  }

  // 👥 جلب جميع الطلبات (للإدمن)
  Future<Map<String, dynamic>> getAllOrders({
    int page = 1,
    int limit = 20,
    String? status,
    String? customerId,
    String? driverId,
  }) async {
    try {
      String endpoint = '/admin/orders?page=$page&limit=$limit';
      if (status != null) endpoint += '&status=$status';
      if (customerId != null) endpoint += '&customerId=$customerId';
      if (driverId != null) endpoint += '&driverId=$driverId';

      final response = await _apiService.get(endpoint);
      
      if (response['success'] == true) {
        return response['data'] ?? {};
      }
      
      throw Exception(response['error'] ?? 'فشل في تحميل الطلبات');
    } catch (e) {
      throw Exception('فشل في تحميل الطلبات: $e');
    }
  }

  // 🛢️ جلب طلبات الوقود المخصصة للسائق
  Future<List<AssignedOrderModel>> getAssignedFuelOrders() async {
    try {
      final response = await _apiService.get('/driver/orders/fuel/assigned');
      
      if (response['success'] == true) {
        final ordersData = response['data']?['orders'] ?? response['orders'] ?? [];
        return (ordersData as List)
            .map((order) => AssignedOrderModel.fromJson(order))
            .toList();
      }
      
      throw Exception(response['error'] ?? 'فشل في تحميل طلبات الوقود');
    } catch (e) {
      throw Exception('فشل في تحميل طلبات الوقود: $e');
    }
  }

  // 🛢️ تحديث طلب وقود (للسائق)
  Future<AssignedOrderModel> updateFuelOrder(String orderId, Map<String, dynamic> updates) async {
    try {
      final response = await _apiService.patch(
        '/driver/orders/fuel/$orderId', 
        body: updates
      );

      if (response['success'] == true) {
        return AssignedOrderModel.fromJson(response['data'] ?? response);
      }
      
      throw Exception(response['error'] ?? 'فشل في تحديث طلب الوقود');
    } catch (e) {
      throw Exception('فشل في تحديث طلب الوقود: $e');
    }
  }

  // 🔍 البحث في الطلبات
  Future<List<dynamic>> searchOrders(String query, {String? type}) async {
    try {
      String endpoint = '/orders/search?query=$query';
      if (type == 'fuel') {
        endpoint = '/orders/fuel/search?query=$query';
      } else if (type == 'product') {
        endpoint = '/orders/product/search?query=$query';
      }

      final response = await _apiService.get(endpoint);
      
      if (response['success'] == true) {
        final ordersData = response['data']?['orders'] ?? response['orders'] ?? [];
        
        if (type == 'fuel') {
          return (ordersData as List)
              .map((order) => AssignedOrderModel.fromJson(order))
              .toList();
        } else {
          return (ordersData as List)
              .map((order) => AssignedOrderModel.fromJson(order))
              .toList();
        }
      }
      
      throw Exception(response['error'] ?? 'فشل في البحث');
    } catch (e) {
      throw Exception('فشل في البحث: $e');
    }
  }
}