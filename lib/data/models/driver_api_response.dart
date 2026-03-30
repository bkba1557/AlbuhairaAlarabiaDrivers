import 'package:delivery_app/data/models/assigned_order_model.dart';

// 📡 موديل استجابة API للسائق
class DriverApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final dynamic error;
  final DateTime timestamp;

  DriverApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.error,
    required this.timestamp,
  });

  factory DriverApiResponse.fromJson(Map<String, dynamic> json, 
      T Function(Map<String, dynamic>)? fromJson) {
    
    T? data;
    if (json['data'] != null && fromJson != null) {
      if (json['data'] is List) {
        // التعامل مع قائمة البيانات
        data = fromJson({'list': json['data']});
      } else {
        data = fromJson(json['data']);
      }
    }
    
    return DriverApiResponse<T>(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: data,
      error: json['error'],
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data,
      'error': error,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  // ✅ استجابة نجاح
  factory DriverApiResponse.success(T data, {String message = 'تمت العملية بنجاح'}) {
    return DriverApiResponse<T>(
      success: true,
      message: message,
      data: data,
      timestamp: DateTime.now(),
    );
  }

  // ✅ استجابة خطأ
  factory DriverApiResponse.error(String errorMessage, {T? data}) {
    return DriverApiResponse<T>(
      success: false,
      message: errorMessage,
      data: data,
      error: errorMessage,
      timestamp: DateTime.now(),
    );
  }

  // ✅ استجابة من API حقيقية
  factory DriverApiResponse.fromRealApi(Map<String, dynamic> apiResponse) {
    return DriverApiResponse<T>(
      success: apiResponse['success'] ?? false,
      message: apiResponse['message'] ?? '',
      data: apiResponse['data'],
      error: apiResponse['error'],
      timestamp: DateTime.now(),
    );
  }
}

// 📊 موديل طلب بيانات السائق من API
class DriverOrdersRequest {
  final String driverId;
  final String status; // 'active', 'completed', 'available'
  final DateTime? fromDate;
  final DateTime? toDate;
  final int limit;
  final int page;

  DriverOrdersRequest({
    required this.driverId,
    this.status = 'active',
    this.fromDate,
    this.toDate,
    this.limit = 20,
    this.page = 1,
  });

  Map<String, dynamic> toApiParams() {
    return {
      'driverId': driverId,
      'status': status,
      'fromDate': fromDate?.toIso8601String(),
      'toDate': toDate?.toIso8601String(),
      'limit': limit,
      'page': page,
    };
  }

  // ✅ تحديث الطلب
  DriverOrdersRequest copyWith({
    String? driverId,
    String? status,
    DateTime? fromDate,
    DateTime? toDate,
    int? limit,
    int? page,
  }) {
    return DriverOrdersRequest(
      driverId: driverId ?? this.driverId,
      status: status ?? this.status,
      fromDate: fromDate ?? this.fromDate,
      toDate: toDate ?? this.toDate,
      limit: limit ?? this.limit,
      page: page ?? this.page,
    );
  }
}

// 🎯 موديل تحديث حالة الطلب
class UpdateOrderStatusRequest {
  final String orderId;
  final String status;
  final String? note;
  final Map<String, dynamic>? location;
  final String driverId;

  UpdateOrderStatusRequest({
    required this.orderId,
    required this.status,
    this.note,
    this.location,
    required this.driverId,
  });

  Map<String, dynamic> toApiBody() {
    return {
      'orderId': orderId,
      'orderType': 'fuel',
      'status': status,
      'note': note,
      'location': location,
      'driverId': driverId,
    };
  }

  // ✅ تحديث حالة إلى "استلام"
  factory UpdateOrderStatusRequest.pickUp(String orderId, String driverId) {
    return UpdateOrderStatusRequest(
      orderId: orderId,
      status: 'picked_up',
      note: 'تم استلام الطلب من المحطة',
      driverId: driverId,
    );
  }

  // ✅ تحديث حالة إلى "قيد التوصيل"
  factory UpdateOrderStatusRequest.inTransit(String orderId, String driverId, 
      {required double lat, required double lng}) {
    return UpdateOrderStatusRequest(
      orderId: orderId,
      status: 'in_transit',
      note: 'في الطريق إلى موقع العميل',
      location: {'lat': lat, 'lng': lng},
      driverId: driverId,
    );
  }

  // ✅ تحديث حالة إلى "تم التسليم"
  factory UpdateOrderStatusRequest.delivered(String orderId, String driverId, 
      String deliveryCode) {
    return UpdateOrderStatusRequest(
      orderId: orderId,
      status: 'delivered',
      note: 'تم التسليم - رمز التحقق: $deliveryCode',
      driverId: driverId,
    );
  }
}

// 🔄 موديل استجابة تحديث الموقع
class LocationUpdateResponse {
  final bool success;
  final String message;
  final DateTime updatedAt;
  final Map<String, dynamic> location;

  LocationUpdateResponse({
    required this.success,
    required this.message,
    required this.updatedAt,
    required this.location,
  });

  factory LocationUpdateResponse.fromJson(Map<String, dynamic> json) {
    return LocationUpdateResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
      location: Map<String, dynamic>.from(json['location'] ?? {}),
    );
  }
}

// 💰 موديل أرباح السائق
class DriverEarningsResponse {
  final double totalEarnings;
  final double weeklyEarnings;
  final double monthlyEarnings;
  final int completedOrders;
  final double averageOrderValue;
  final List<EarningItem> earnings;

  DriverEarningsResponse({
    required this.totalEarnings,
    required this.weeklyEarnings,
    required this.monthlyEarnings,
    required this.completedOrders,
    required this.averageOrderValue,
    required this.earnings,
  });

  factory DriverEarningsResponse.fromJson(Map<String, dynamic> json) {
    return DriverEarningsResponse(
      totalEarnings: (json['totalEarnings'] ?? 0).toDouble(),
      weeklyEarnings: (json['weeklyEarnings'] ?? 0).toDouble(),
      monthlyEarnings: (json['monthlyEarnings'] ?? 0).toDouble(),
      completedOrders: json['completedOrders'] ?? 0,
      averageOrderValue: (json['averageOrderValue'] ?? 0).toDouble(),
      earnings: (json['earnings'] as List? ?? [])
          .map((item) => EarningItem.fromJson(item))
          .toList(),
    );
  }
}

// 💵 موديل عنصر الأرباح
class EarningItem {
  final DateTime date;
  final double amount;
  final int ordersCount;
  final String period;

  EarningItem({
    required this.date,
    required this.amount,
    required this.ordersCount,
    required this.period,
  });

  factory EarningItem.fromJson(Map<String, dynamic> json) {
    return EarningItem(
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      amount: (json['amount'] ?? 0).toDouble(),
      ordersCount: json['ordersCount'] ?? 0,
      period: json['period'] ?? 'daily',
    );
  }
}