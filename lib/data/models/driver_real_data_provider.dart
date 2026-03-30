import 'dart:async'; // ✅ إضافة هذه المكتبة للـ timeout
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:delivery_app/data/models/assigned_order_model.dart';

// 📡 موفر بيانات حقيقية للسائق - متوافق مع الباك إند الحقيقي
class DriverRealDataProvider {
  final String baseUrl;
  final String driverId;
  final String token;
  final Duration timeoutDuration; // ✅ إضافة متغير للـ timeout

  DriverRealDataProvider({
    required this.baseUrl,
    required this.driverId,
    required this.token,
    this.timeoutDuration = const Duration(seconds: 30), // ✅ قيمة افتراضية
  });

  // ✅ رؤوس HTTP المصادقة
  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      };

  // ✅ دالة مساعدة للطلبات مع timeout
  Future<http.Response> _makeRequest(
    Future<http.Response> Function() requestFn,
  ) async {
    try {
      return await requestFn().timeout(
        timeoutDuration,
        onTimeout: () => http.Response(
          json.encode({
            'success': false,
            'error': 'انتهت مهلة الاتصال',
            'message': 'فشل الاتصال بالسيرفر',
          }),
          408, // Request Timeout
        ),
      );
    } on TimeoutException {
      return http.Response(
        json.encode({
          'success': false,
          'error': 'انتهت مهلة الاتصال',
          'message': 'فشل الاتصال بالسيرفر',
        }),
        408,
      );
    } catch (e) {
      return http.Response(
        json.encode({
          'success': false,
          'error': 'خطأ في الاتصال: $e',
          'message': 'فشل في الاتصال بالسيرفر',
        }),
        500,
      );
    }
  }

  // ============ لوحة تحكم السائق ============
  Future<DriverDashboardResponse> fetchDriverDashboard() async {
    try {
      print('📊 جلب لوحة تحكم السائق...');

      final response = await _makeRequest(() => http.get(
            Uri.parse('$baseUrl/api/driver/dashboard'),
            headers: _headers,
          ));

      print('📥 استجابة لوحة التحكم: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return DriverDashboardResponse.fromJson(data);
      } else if (response.statusCode == 401) {
        return DriverDashboardResponse(
          success: false,
          error: 'انتهت جلسة الدخول. يرجى تسجيل الدخول مرة أخرى',
        );
      } else if (response.statusCode == 403) {
        return DriverDashboardResponse(
          success: false,
          error: 'غير مسموح بالوصول للوحة السائق',
        );
      } else if (response.statusCode == 408) {
        return DriverDashboardResponse(
          success: false,
          error: 'انتهت مهلة الاتصال',
        );
      } else {
        return DriverDashboardResponse(
          success: false,
          error: 'خطأ في الخادم: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('❌ خطأ في جلب لوحة التحكم: $e');
      return DriverDashboardResponse(
        success: false,
        error: 'خطأ في الاتصال: $e',
      );
    }
  }

  // ============ الطلبات المتاحة ============
  Future<AvailableOrdersResponse> fetchAvailableOrders() async {
    try {
      print('📦 جلب الطلبات المتاحة...');

      final response = await _makeRequest(() => http.get(
            Uri.parse('$baseUrl/api/driver/available-orders'),
            headers: _headers,
          ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return AvailableOrdersResponse.fromJson(data);
      } else if (response.statusCode == 401) {
        return AvailableOrdersResponse(
          success: false,
          error: 'غير مصرح بالوصول',
          orders: [],
        );
      } else if (response.statusCode == 408) {
        return AvailableOrdersResponse(
          success: false,
          error: 'انتهت مهلة الاتصال',
          orders: [],
        );
      } else {
        return AvailableOrdersResponse(
          success: false,
          error: 'خطأ: ${response.statusCode}',
          orders: [],
        );
      }
    } catch (e) {
      print('❌ خطأ في جلب الطلبات المتاحة: $e');
      return AvailableOrdersResponse(
        success: false,
        error: 'خطأ في الاتصال: $e',
        orders: [],
      );
    }
  }

  // ============ الطلبات النشطة ============
  Future<ActiveOrdersResponse> fetchActiveOrders() async {
    try {
      print('🚚 جلب الطلبات النشطة...');

      final response = await _makeRequest(() => http.get(
            Uri.parse('$baseUrl/api/driver/active-orders'),
            headers: _headers,
          ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return ActiveOrdersResponse.fromJson(data);
      } else if (response.statusCode == 401) {
        return ActiveOrdersResponse(
          success: false,
          error: 'غير مصرح بالوصول',
          orders: [],
        );
      } else if (response.statusCode == 408) {
        return ActiveOrdersResponse(
          success: false,
          error: 'انتهت مهلة الاتصال',
          orders: [],
        );
      } else {
        return ActiveOrdersResponse(
          success: false,
          error: 'خطأ: ${response.statusCode}',
          orders: [],
        );
      }
    } catch (e) {
      print('❌ خطأ في جلب الطلبات النشطة: $e');
      return ActiveOrdersResponse(
        success: false,
        error: 'خطأ في الاتصال: $e',
        orders: [],
      );
    }
  }

  // ============ قبول طلب ============
  Future<AcceptOrderResponse> acceptOrder({
    required String orderId,
    required String orderType,
  }) async {
    try {
      print('✅ قبول الطلب: $orderId, النوع: $orderType');

      final response = await _makeRequest(() => http.post(
            Uri.parse('$baseUrl/api/driver/accept-order'),
            headers: _headers,
            body: json.encode({
              'orderId': orderId,
              'orderType': orderType,
            }),
          ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return AcceptOrderResponse.fromJson(data);
      } else if (response.statusCode == 404) {
        return AcceptOrderResponse(
          success: false,
          error: 'الطلب غير موجود أو غير متاح',
          message: 'الطلب غير موجود أو غير متاح',
        );
      } else if (response.statusCode == 403) {
        return AcceptOrderResponse(
          success: false,
          error: 'غير مسموح بقبول الطلبات',
          message: 'غير مسموح بقبول الطلبات',
        );
      } else if (response.statusCode == 408) {
        return AcceptOrderResponse(
          success: false,
          error: 'انتهت مهلة الاتصال',
          message: 'انتهت مهلة الاتصال',
        );
      } else {
        return AcceptOrderResponse(
          success: false,
          error: 'خطأ في الخادم: ${response.statusCode}',
          message: 'فشل في قبول الطلب',
        );
      }
    } catch (e) {
      print('❌ خطأ في قبول الطلب: $e');
      return AcceptOrderResponse(
        success: false,
        error: 'خطأ في الاتصال: $e',
        message: 'فشل في قبول الطلب',
      );
    }
  }

  // ============ تحديث موقع السائق ============
  Future<UpdateLocationResponse> updateDriverLocation({
    required double lat,
    required double lng,
    String? address,
  }) async {
    try {
      print('📍 تحديث موقع السائق: ($lat, $lng)');

      final body = <String, dynamic>{
        'lat': lat,
        'lng': lng,
      };

      if (address != null && address.isNotEmpty) {
        body['address'] = address;
      }

      final response = await _makeRequest(() => http.post(
            Uri.parse('$baseUrl/api/driver/update-location'),
            headers: _headers,
            body: json.encode(body),
          ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return UpdateLocationResponse.fromJson(data);
      } else if (response.statusCode == 403) {
        return UpdateLocationResponse(
          success: false,
          error: 'غير مسموح بتحديث الموقع',
          message: 'غير مسموح بتحديث الموقع',
        );
      } else if (response.statusCode == 408) {
        return UpdateLocationResponse(
          success: false,
          error: 'انتهت مهلة الاتصال',
          message: 'انتهت مهلة الاتصال',
        );
      } else {
        return UpdateLocationResponse(
          success: false,
          error: 'خطأ في الخادم: ${response.statusCode}',
          message: 'فشل في تحديث الموقع',
        );
      }
    } catch (e) {
      print('❌ خطأ في تحديث الموقع: $e');
      return UpdateLocationResponse(
        success: false,
        error: 'خطأ في الاتصال: $e',
        message: 'فشل في تحديث الموقع',
      );
    }
  }

  // ============ تحديث حالة الطلب ============
  Future<UpdateOrderStatusResponse> updateOrderStatus({
    required String orderId,
    required String orderType,
    required String status,
    String? note,
    Map<String, dynamic>? location,
  }) async {
    try {
      print('🎯 تحديث حالة الطلب: $orderId, الحالة: $status');

      final body = <String, dynamic>{
        'orderId': orderId,
        'orderType': orderType,
        'status': status,
      };

      if (note != null && note.isNotEmpty) {
        body['note'] = note;
      }

      if (location != null) {
        body['location'] = location;
      }

      final response = await _makeRequest(() => http.patch(
            Uri.parse('$baseUrl/api/driver/order-status'),
            headers: _headers,
            body: json.encode(body),
          ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return UpdateOrderStatusResponse.fromJson(data);
      } else if (response.statusCode == 404) {
        return UpdateOrderStatusResponse(
          success: false,
          error: 'الطلب غير موجود أو غير مخصص لك',
          message: 'الطلب غير موجود أو غير مخصص لك',
        );
      } else if (response.statusCode == 403) {
        return UpdateOrderStatusResponse(
          success: false,
          error: 'غير مسموح بتحديث حالة الطلب',
          message: 'غير مسموح بتحديث حالة الطلب',
        );
      } else if (response.statusCode == 408) {
        return UpdateOrderStatusResponse(
          success: false,
          error: 'انتهت مهلة الاتصال',
          message: 'انتهت مهلة الاتصال',
        );
      } else {
        return UpdateOrderStatusResponse(
          success: false,
          error: 'خطأ في الخادم: ${response.statusCode}',
          message: 'فشل في تحديث حالة الطلب',
        );
      }
    } catch (e) {
      print('❌ خطأ في تحديث حالة الطلب: $e');
      return UpdateOrderStatusResponse(
        success: false,
        error: 'خطأ في الاتصال: $e',
        message: 'فشل في تحديث حالة الطلب',
      );
    }
  }

  // ============ جلب أرباح السائق ============
  Future<DriverEarningsResponse> fetchDriverEarnings(
      {String period = 'monthly'}) async {
    try {
      print('💰 جلب أرباح السائق، الفترة: $period');

      final response = await _makeRequest(() => http.get(
            Uri.parse('$baseUrl/api/driver/earnings?period=$period'),
            headers: _headers,
          ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return DriverEarningsResponse.fromJson(data);
      } else if (response.statusCode == 403) {
        return DriverEarningsResponse(
          success: false,
          error: 'غير مسموح بالوصول لبيانات الأرباح',
          totalEarnings: 0,
          completedOrders: 0,
          rating: 0,
          orderEarnings: 0,
          tips: 0,
          deductions: 0,
          chartData: [],
        );
      } else if (response.statusCode == 408) {
        return DriverEarningsResponse(
          success: false,
          error: 'انتهت مهلة الاتصال',
          totalEarnings: 0,
          completedOrders: 0,
          rating: 0,
          orderEarnings: 0,
          tips: 0,
          deductions: 0,
          chartData: [],
        );
      } else {
        return DriverEarningsResponse(
          success: false,
          error: 'خطأ في الخادم: ${response.statusCode}',
          totalEarnings: 0,
          completedOrders: 0,
          rating: 0,
          orderEarnings: 0,
          tips: 0,
          deductions: 0,
          chartData: [],
        );
      }
    } catch (e) {
      print('❌ خطأ في جلب الأرباح: $e');
      return DriverEarningsResponse(
        success: false,
        error: 'خطأ في الاتصال: $e',
        totalEarnings: 0,
        completedOrders: 0,
        rating: 0,
        orderEarnings: 0,
        tips: 0,
        deductions: 0,
        chartData: [],
      );
    }
  }

  // ============ جلب إحصائيات السائق ============
  Future<DriverStatsResponse> fetchDriverStats() async {
    try {
      print('📊 جلب إحصائيات السائق...');

      final response = await _makeRequest(() => http.get(
            Uri.parse('$baseUrl/api/driver/stats'),
            headers: _headers,
          ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return DriverStatsResponse.fromJson(data);
      } else if (response.statusCode == 408) {
        return DriverStatsResponse(
          success: false,
          error: 'انتهت مهلة الاتصال',
          stats: DriverStatsData(
            overall: DriverPeriodStats(
              totalOrders: 0,
              completedOrders: 0,
              cancelledOrders: 0,
              totalEarnings: 0,
              rating: 0,
              ratingCount: 0,
              totalDistance: 0,
            ),
            weekly: DriverPeriodStats(
              totalOrders: 0,
              completedOrders: 0,
              cancelledOrders: 0,
              totalEarnings: 0,
              rating: 0,
              ratingCount: 0,
              totalDistance: 0,
            ),
            monthly: DriverPeriodStats(
              totalOrders: 0,
              completedOrders: 0,
              cancelledOrders: 0,
              totalEarnings: 0,
              rating: 0,
              ratingCount: 0,
              totalDistance: 0,
            ),
          ),
        );
      } else {
        return DriverStatsResponse(
          success: false,
          error: 'خطأ في الخادم: ${response.statusCode}',
          stats: DriverStatsData(
            overall: DriverPeriodStats(
              totalOrders: 0,
              completedOrders: 0,
              cancelledOrders: 0,
              totalEarnings: 0,
              rating: 0,
              ratingCount: 0,
              totalDistance: 0,
            ),
            weekly: DriverPeriodStats(
              totalOrders: 0,
              completedOrders: 0,
              cancelledOrders: 0,
              totalEarnings: 0,
              rating: 0,
              ratingCount: 0,
              totalDistance: 0,
            ),
            monthly: DriverPeriodStats(
              totalOrders: 0,
              completedOrders: 0,
              cancelledOrders: 0,
              totalEarnings: 0,
              rating: 0,
              ratingCount: 0,
              totalDistance: 0,
            ),
          ),
        );
      }
    } catch (e) {
      print('❌ خطأ في جلب الإحصائيات: $e');
      return DriverStatsResponse(
        success: false,
        error: 'خطأ في الاتصال: $e',
        stats: DriverStatsData(
          overall: DriverPeriodStats(
            totalOrders: 0,
            completedOrders: 0,
            cancelledOrders: 0,
            totalEarnings: 0,
            rating: 0,
            ratingCount: 0,
            totalDistance: 0,
          ),
          weekly: DriverPeriodStats(
            totalOrders: 0,
            completedOrders: 0,
            cancelledOrders: 0,
            totalEarnings: 0,
            rating: 0,
            ratingCount: 0,
            totalDistance: 0,
          ),
          monthly: DriverPeriodStats(
            totalOrders: 0,
            completedOrders: 0,
            cancelledOrders: 0,
            totalEarnings: 0,
            rating: 0,
            ratingCount: 0,
            totalDistance: 0,
          ),
        ),
      );
    }
  }

  // ============ جلب ملف السائق الشخصي ============
  Future<Map<String, dynamic>> fetchDriverProfile() async {
    try {
      print('👤 جلب ملف السائق الشخصي...');

      final response = await _makeRequest(() => http.get(
            Uri.parse('$baseUrl/api/driver/profile'),
            headers: _headers,
          ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['driver'] ?? data['data'] ?? {};
        }
      } else if (response.statusCode == 404) {
        return {'error': 'السائق غير موجود'};
      } else if (response.statusCode == 408) {
        return {'error': 'انتهت مهلة الاتصال'};
      }

      return {};
    } catch (e) {
      print('❌ خطأ في جلب الملف الشخصي: $e');
      return {'error': 'خطأ في الاتصال: $e'};
    }
  }

  // ============ جلب تفاصيل طلب محدد ============
  Future<AssignedOrderModel?> fetchOrderDetails(String orderId) async {
    try {
      print('🔍 جلب تفاصيل الطلب: $orderId');

      final response = await _makeRequest(() => http.get(
            Uri.parse('$baseUrl/api/orders/$orderId'),
            headers: _headers,
          ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['order'] != null) {
          return AssignedOrderModel.fromJson(data['order']);
        }
      } else if (response.statusCode == 408) {
        print('⏰ انتهت مهلة الاتصال لجلب تفاصيل الطلب');
        return null;
      }

      return null;
    } catch (e) {
      print('❌ خطأ في جلب تفاصيل الطلب: $e');
      return null;
    }
  }

  // ============ التحقق من صحة التوكن ============
  Future<bool> validateToken() async {
    try {
      print('🔐 التحقق من صحة التوكن...');

      final response = await _makeRequest(() => http.get(
            Uri.parse('$baseUrl/api/auth/verify-token'),
            headers: _headers,
          ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] == true;
      } else if (response.statusCode == 408) {
        print('⏰ انتهت مهلة الاتصال للتحقق من التوكن');
        return false;
      }

      return false;
    } catch (e) {
      print('❌ خطأ في التحقق من التوكن: $e');
      return false;
    }
  }

  // ============ التحقق من حالة الاتصال بالسيرفر ============
  Future<bool> checkServerConnection() async {
    try {
      final response = await _makeRequest(() => http.get(
            Uri.parse('$baseUrl/api/health'),
          ));

      return response.statusCode == 200;
    } catch (e) {
      print('❌ السيرفر غير متصل: $e');
      return false;
    }
  }

  // ============ دوال مساعدة ============

  // ✅ جلب جميع البيانات دفعة واحدة (للتهيئة الأولية)
  Future<Map<String, dynamic>> fetchAllInitialData() async {
    try {
      print('🔄 جلب جميع البيانات الأولية...');

      final results = await Future.wait([
        fetchDriverProfile(),
        fetchDriverDashboard(),
        fetchAvailableOrders(),
        fetchActiveOrders(),
      ], eagerError: true)
          .timeout(
        Duration(seconds: timeoutDuration.inSeconds * 2),
        onTimeout: () {
          print('⏰ انتهت مهلة جلب البيانات الأولية');
          return [
            {'error': 'انتهت مهلة الاتصال'},
            DriverDashboardResponse(
                success: false, error: 'انتهت مهلة الاتصال'),
            AvailableOrdersResponse(
                success: false, error: 'انتهت مهلة الاتصال', orders: []),
            ActiveOrdersResponse(
                success: false, error: 'انتهت مهلة الاتصال', orders: []),
          ];
        },
      );

      return {
        'profile': results[0],
        'dashboard': results[1],
        'availableOrders': results[2],
        'activeOrders': results[3],
        'success': true,
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      print('❌ خطأ في جلب البيانات الأولية: $e');
      return {
        'success': false,
        'error': 'فشل في جلب البيانات الأولية: $e',
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  // ✅ تحديث جميع البيانات (للـ refresh)
  Future<Map<String, dynamic>> refreshAllData() async {
    try {
      print('🔄 تحديث جميع البيانات...');

      final results = await Future.wait([
        fetchDriverDashboard(),
        fetchAvailableOrders(),
        fetchActiveOrders(),
        fetchDriverStats(),
      ]).timeout(
        Duration(seconds: timeoutDuration.inSeconds * 2),
        onTimeout: () {
          print('⏰ انتهت مهلة تحديث البيانات');
          return [
            DriverDashboardResponse(
                success: false, error: 'انتهت مهلة الاتصال'),
            AvailableOrdersResponse(
                success: false, error: 'انتهت مهلة الاتصال', orders: []),
            ActiveOrdersResponse(
                success: false, error: 'انتهت مهلة الاتصال', orders: []),
            DriverStatsResponse(
              success: false,
              error: 'انتهت مهلة الاتصال',
              stats: DriverStatsData(
                overall: DriverPeriodStats(
                  totalOrders: 0,
                  completedOrders: 0,
                  cancelledOrders: 0,
                  totalEarnings: 0,
                  rating: 0,
                  ratingCount: 0,
                  totalDistance: 0,
                ),
                weekly: DriverPeriodStats(
                  totalOrders: 0,
                  completedOrders: 0,
                  cancelledOrders: 0,
                  totalEarnings: 0,
                  rating: 0,
                  ratingCount: 0,
                  totalDistance: 0,
                ),
                monthly: DriverPeriodStats(
                  totalOrders: 0,
                  completedOrders: 0,
                  cancelledOrders: 0,
                  totalEarnings: 0,
                  rating: 0,
                  ratingCount: 0,
                  totalDistance: 0,
                ),
              ),
            ),
          ];
        },
      );

      return {
        'dashboard': results[0],
        'availableOrders': results[1],
        'activeOrders': results[2],
        'stats': results[3],
        'success': true,
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      print('❌ خطأ في تحديث البيانات: $e');
      return {
        'success': false,
        'error': 'فشل في تحديث البيانات: $e',
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }
}
