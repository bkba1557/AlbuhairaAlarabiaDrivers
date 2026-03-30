import 'dart:convert';
import 'package:delivery_app/core/services/api_service.dart';
import 'package:delivery_app/core/services/auth_service.dart';
import 'package:delivery_app/data/models/assigned_order_model.dart';
import 'package:delivery_app/data/models/driver_model.dart';
import 'package:delivery_app/data/models/location_model.dart';

class DriverRepository {
  final ApiService apiService;
  final AuthService authService;

  DriverRepository({
    required this.authService,
  }) : apiService = ApiService() {
    print('🚀 DriverRepository created with ApiService');
  }

  // 👤 الحصول على بيانات السائق الشخصية
  Future<DriverModel> getDriverProfile() async {
    try {
      print('🔍 Calling /driver/profile via ApiService');

      final data = await apiService.get('/driver/profile');
      print('✅ Profile response: ${data['success']}');

      if (data['success'] == true) {
        return DriverModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception(data['error'] ?? 'فشل في تحميل بيانات السائق');
      }
    } catch (e) {
      print('❌ getDriverProfile error: $e');
      rethrow;
    }
  }

  // أصلح هذه الدالة:
  Future<List<AssignedOrderModel>> getAssignedOrders({
    String? status,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      // ❌ خطأ: '/driver/orders/assigned'
      // ✅ صحيح: '/driver/available-orders' أو '/driver/active-orders'

      // اعتماداً على ما تريده:
      String endpoint = '/driver/orders/available?page=$page&limit=$limit';

      if (status != null) {
        endpoint += '&status=$status';
      }

      final data = await apiService.get(endpoint);
      final orders = data['data']?['orders'] ?? [];

      return orders
          .map<AssignedOrderModel>((e) => AssignedOrderModel.fromJson(e))
          .toList();
    } catch (e) {
      print('❌ getAssignedOrders error: $e');
      rethrow;
    }
  }

  Future<List<AssignedOrderModel>> getAllMyOrders() async {
    try {
      final data = await apiService.get('/driver/orders/all');

      final orders = data['orders'] ?? [];

      return orders
          .map<AssignedOrderModel>((e) => AssignedOrderModel.fromJson(e))
          .toList();
    } catch (e) {
      print('❌ getAllMyOrders error: $e');
      rethrow;
    }
  }

  Future<AssignedOrderModel> getOrderDetails(String orderId) async {
    try {
      final data = await apiService.get('/driver/orders/$orderId');

      if (data['success'] == true) {
        final orderJson = data['order']; // 👈 ده المهم
        if (orderJson == null) {
          throw Exception('بيانات الطلب غير موجودة في الرد');
        }
        return AssignedOrderModel.fromJson(orderJson);
      } else {
        throw Exception(data['error'] ?? 'فشل في جلب تفاصيل الطلب');
      }
    } catch (e) {
      print('❌ getOrderDetails error: $e');
      rethrow;
    }
  }

  Future<AssignedOrderModel> acceptAvailableOrder(
      AssignedOrderModel order) async {
    try {
      final data = await apiService.post(
        '/driver/accept-order',
        body: {
          'orderId': order.id,
          'serviceType': order.serviceType, // ❗ بدون toLowerCase
        },
      );

      if (data['success'] != true) {
        throw Exception(data['error'] ?? 'فشل في قبول الطلب');
      }

      if (data['order'] == null) {
        throw Exception('السيرفر لم يرجع بيانات الطلب');
      }

      return AssignedOrderModel.fromJson(data['order']);
    } catch (e) {
      print('❌ acceptAvailableOrder error: $e');
      rethrow;
    }
  }

  Future<AssignedOrderModel> updateOrderStatus({
    required String orderId,
    required String status,
    String? note,
    double? lat,
    double? lng,
  }) async {
    try {
      final body = <String, dynamic>{
        'orderId': orderId,
        'status': status,
        if (note != null) 'note': note,
        if (lat != null && lng != null) 'location': {'lat': lat, 'lng': lng},
      };

      final data = await apiService.patch('/driver/order-status', body: body);

      if (data['success'] == true) {
        return AssignedOrderModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception(data['error'] ?? 'فشل في تحديث حالة الطلب');
      }
    } catch (e) {
      print('❌ updateOrderStatus error: $e');
      rethrow;
    }
  }

  Future<void> updateLocation({
    required double lat,
    required double lng,
    required String address,
  }) async {
    try {
      await apiService.post('/driver/location', body: {
        'lat': lat,
        'lng': lng,
        'address': address,
      });
    } catch (e) {
      print('❌ updateLocation error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getEarnings({String period = 'monthly'}) async {
    try {
      final data = await apiService.get('/driver/earnings?period=$period');

      if (data['success'] == true) {
        return data['data'] ?? {};
      } else {
        throw Exception(data['error'] ?? 'فشل في جلب بيانات الأرباح');
      }
    } catch (e) {
      print('❌ getEarnings error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getStats() async {
    try {
      final data = await apiService.get('/driver/stats');

      if (data['success'] == true) {
        return data['data'] ?? {};
      } else {
        throw Exception(data['error'] ?? 'فشل في جلب الإحصائيات');
      }
    } catch (e) {
      print('❌ getStats error: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getNotifications() async {
    try {
      final data = await apiService.get('/driver/notifications');

      if (data['success'] == true) {
        return (data['data']?['notifications'] ?? [])
            .map<Map<String, dynamic>>(
                (notif) => Map<String, dynamic>.from(notif ?? {}))
            .toList();
      } else {
        throw Exception(data['error'] ?? 'فشل في جلب الإشعارات');
      }
    } catch (e) {
      print('❌ getNotifications error: $e');
      rethrow;
    }
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await apiService.patch('/driver/notifications/$notificationId/read');
    } catch (e) {
      print('❌ markNotificationAsRead error: $e');
      rethrow;
    }
  }

  Future<List<AssignedOrderModel>> getAvailableOrders() async {
    try {
      final data = await apiService.get('/driver/orders/available');

      final orders = data['orders'] ?? [];

      return orders
          .map<AssignedOrderModel>((e) => AssignedOrderModel.fromJson(e))
          .toList();
    } catch (e) {
      print('❌ getAvailableOrders error: $e');
      rethrow;
    }
  }

  Future<void> updateOnlineStatus(bool isOnline) async {
    await apiService.post(
      '/driver/online-status',
      body: {'isOnline': isOnline},
    );
  }

  Future<void> sendMessage({
    required String orderId,
    required String message,
    String? customerId,
  }) async {
    try {
      final body = {
        'orderId': orderId,
        'message': message,
        if (customerId != null) 'customerId': customerId,
      };

      await apiService.post('/driver/messages', body: body);
    } catch (e) {
      print('❌ sendMessage error: $e');
      rethrow;
    }
  }

  Future<DriverModel> updateProfile(Map<String, dynamic> updates) async {
    try {
      final data = await apiService.patch('/driver/profile', body: updates);

      if (data['success'] == true) {
        return DriverModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception(data['error'] ?? 'فشل في تحديث الملف الشخصي');
      }
    } catch (e) {
      print('❌ updateProfile error: $e');
      rethrow;
    }
  }

  Future<String> uploadProfileImage(String imagePath) async {
    try {
      final data = await apiService.post('/driver/profile/image', body: {
        'image': imagePath,
      });

      if (data['success'] == true) {
        return data['data']?['imageUrl'] ?? imagePath;
      } else {
        throw Exception(data['error'] ?? 'فشل في رفع الصورة');
      }
    } catch (e) {
      print('❌ uploadProfileImage error: $e');
      rethrow;
    }
  }

  Future<void> updateVehicle(Map<String, dynamic> vehicleData) async {
    try {
      await apiService.patch('/driver/vehicle', body: vehicleData);
    } catch (e) {
      print('❌ updateVehicle error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getPerformance() async {
    try {
      final data = await apiService.get('/driver/performance');

      if (data['success'] == true) {
        return data['data'] ?? {};
      } else {
        throw Exception(data['error'] ?? 'فشل في جلب بيانات الأداء');
      }
    } catch (e) {
      print('❌ getPerformance error: $e');
      rethrow;
    }
  }

  Future<LocationModel> getDriverLocation() async {
    try {
      final data = await apiService.get('/driver/location');

      if (data['success'] == true) {
        return LocationModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception(data['error'] ?? 'فشل في جلب الموقع');
      }
    } catch (e) {
      print('❌ getDriverLocation error: $e');
      rethrow;
    }
  }

  Future<void> updateFCMToken(String token) async {
    try {
      await apiService.post('/driver/fcm-token', body: {
        'fcmToken': token,
      });
    } catch (e) {
      print('❌ updateFCMToken error: $e');
      rethrow;
    }
  }

  Future<List<AssignedOrderModel>> getFuelOrders({String? status}) async {
    try {
      String endpoint = '/driver/orders/fuel';
      if (status != null) endpoint += '?status=$status';

      final data = await apiService.get(endpoint);

      if (data['success'] == true) {
        final ordersData = data['data']?['orders'] ?? data['orders'] ?? [];
        return (ordersData as List)
            .map((order) => AssignedOrderModel.fromJson(order))
            .toList();
      } else {
        throw Exception(data['error'] ?? 'فشل في جلب طلبات الوقود');
      }
    } catch (e) {
      print('❌ getFuelOrders error: $e');
      rethrow;
    }
  }

  Future<AssignedOrderModel> deliverOrder({
    required String orderId,
    required String deliveryCode,
  }) async {
    try {
      final data =
          await apiService.post('/driver/orders/$orderId/deliver', body: {
        'deliveryCode': deliveryCode,
      });

      if (data['success'] == true) {
        return AssignedOrderModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception(data['error'] ?? 'فشل في تسليم الطلب');
      }
    } catch (e) {
      print('❌ deliverOrder error: $e');
      rethrow;
    }
  }

  Future<AssignedOrderModel> pickUpOrder({
    required String orderId,
    LocationModel? location,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (location != null) {
        body['location'] = location.toJson();
      }

      final data =
          await apiService.post('/driver/orders/$orderId/pickup', body: body);

      if (data['success'] == true) {
        return AssignedOrderModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception(data['error'] ?? 'فشل في استلام الطلب');
      }
    } catch (e) {
      print('❌ pickUpOrder error: $e');
      rethrow;
    }
  }

  Future<List<AssignedOrderModel>> getCompletedOrders({String? status}) async {
    try {
      String endpoint = '/driver/completed-orders';
      if (status != null) endpoint += '?status=$status';

      final data = await apiService.get(endpoint);

      if (data['success'] == true) {
        final ordersData = data['data']?['orders'] ?? data['orders'] ?? [];
        return (ordersData as List)
            .map((order) => AssignedOrderModel.fromJson(order))
            .toList();
      } else {
        throw Exception(data['error'] ?? 'فشل في جلب الطلبات المكتملة');
      }
    } catch (e) {
      print('❌ getCompletedOrders error: $e');
      rethrow;
    }
  }

  Future<List<AssignedOrderModel>> getActiveOrders() async {
    try {
      final data = await apiService.get('/driver/orders/active');

      final orders = data['orders'] ?? [];

      return orders
          .map<AssignedOrderModel>((e) => AssignedOrderModel.fromJson(e))
          .toList();
    } catch (e) {
      print('❌ getActiveOrders error: $e');
      rethrow;
    }
  }

  Future<AssignedOrderModel> updateOrderNotes({
    required String orderId,
    required String notes,
  }) async {
    try {
      final data =
          await apiService.patch('/driver/orders/$orderId/notes', body: {
        'notes': notes,
      });

      if (data['success'] == true) {
        return AssignedOrderModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception(data['error'] ?? 'فشل في تحديث الملاحظات');
      }
    } catch (e) {
      print('❌ updateOrderNotes error: $e');
      rethrow;
    }
  }

  void reset() {
    // يمكن إضافة أي تنظيف هنا
  }

  Future<bool> checkConnection() async {
    try {
      await apiService.get('/health');
      return true;
    } catch (e) {
      return false;
    }
  }
}
