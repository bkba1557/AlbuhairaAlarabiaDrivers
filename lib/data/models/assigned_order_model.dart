// data/models/assigned_order_model.dart
import 'package:flutter/material.dart';
import 'package:delivery_app/data/models/location_model.dart';

// 🚚 موديل طلب مخصص للسائق (متوافق 100% مع الباك إند)
class AssignedOrderModel {
  // 🎯 البيانات الأساسية من MongoDB
  final String id;
  final String orderNumber;
  final String status;
  final String serviceType;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  // 👤 بيانات العميل
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String? customerEmail;

  // 🚗 بيانات السائق
  final String? driverId;
  final String? driverName;

  // 📍 موقع التسليم
  final LocationModel deliveryLocation;

  // 💰 التسعير
  final OrderPricing pricing;

  // 💳 الدفع
  final OrderPayment payment;

  // ⛽ تفاصيل الوقود (إذا كان الطلب وقود)
  final FuelDetails? fuelDetails;

  // 🚙 معلومات المركبة
  final VehicleInfo? vehicleInfo;

  // 🕐 التواريخ المهمة
  final DateTime? assignedToDriverAt;
  final DateTime? pickedUpAt;
  final DateTime? deliveredAt;

  // 📍 التتبع
  final List<OrderTracking> tracking;

  // 📝 الملاحظات
  final String? customerNotes;
  final String? adminNotes;
  final String? supervisorNotes;

  // 🔢 الأكواد
  final String? deliveryCode;

  // 🎯 حالة الموافقة
  final String? approvedBy;
  final DateTime? approvedAt;
  final String? confirmedBy;
  final DateTime? confirmedAt;

  AssignedOrderModel({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.serviceType,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail,
    required this.driverId,
    this.driverName,
    required this.deliveryLocation,
    required this.pricing,
    required this.payment,
    this.fuelDetails,
    this.vehicleInfo,
    this.assignedToDriverAt,
    this.pickedUpAt,
    this.deliveredAt,
    required this.tracking,
    this.customerNotes,
    this.adminNotes,
    this.supervisorNotes,
    this.deliveryCode,
    this.approvedBy,
    this.approvedAt,
    this.confirmedBy,
    this.confirmedAt,
  });

  factory AssignedOrderModel.fromJson(Map<String, dynamic> json) {
    final customerData = _extractCustomerData(json);
    final driverData = _extractDriverData(json);

    // ✅ دالة آمنة 100% لتحويل التواريخ
    DateTime parseDate(dynamic value) {
      if (value == null) return DateTime.now();
      if (value is DateTime) return value;
      return DateTime.tryParse(value.toString()) ?? DateTime.now();
    }

    return AssignedOrderModel(
      id: json['_id']?.toString() ?? '',
      orderNumber: json['orderNumber']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      serviceType: json['serviceType']?.toString() ?? 'fuel',
      description: json['description']?.toString() ?? '',

      // ✅ FIX HERE
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),

      // 👤 العميل
      customerId: customerData['id'] ?? '',
      customerName: customerData['name'] ?? 'عميل',
      customerPhone: customerData['phone'] ?? '',
      customerEmail: customerData['email'],

      // 🚗 السائق
      driverId: driverData['id'],
      driverName: driverData['name'],

      // 📍 الموقع
      deliveryLocation: LocationModel.fromJson(json['deliveryLocation'] ?? {}),

      // 💰 التسعير
      pricing: OrderPricing.fromJson(json['pricing'] ?? {}),

      // 💳 الدفع
      payment: OrderPayment.fromJson(json['payment'] ?? {}),

      // ⛽ الوقود
      fuelDetails: json['fuelDetails'] != null
          ? FuelDetails.fromJson(json['fuelDetails'])
          : null,

      // 🚙 المركبة
      vehicleInfo: json['vehicleInfo'] != null
          ? VehicleInfo.fromJson(json['vehicleInfo'])
          : null,

      // 🕐 التواريخ المهمة
      assignedToDriverAt: parseDate(json['assignedToDriverAt']),
      pickedUpAt: parseDate(json['pickedUpAt']),
      deliveredAt: parseDate(json['deliveredAt']),

      // 📍 التتبع
      tracking: (json['tracking'] as List? ?? [])
          .map((e) => OrderTracking.fromJson(e))
          .toList(),

      // 📝 ملاحظات
      customerNotes: json['customerNotes']?.toString(),
      adminNotes: json['adminNotes']?.toString(),
      supervisorNotes: json['supervisorNotes']?.toString(),

      // 🔢 الأكواد
      deliveryCode: json['deliveryCode']?.toString(),

      // ✅ الموافقات
      approvedBy: json['approvedBy']?.toString(),
      approvedAt: parseDate(json['approvedAt']),
      confirmedBy: json['confirmedBy']?.toString(),
      confirmedAt: parseDate(json['confirmedAt']),
    );
  }

  // ✅ استخراج بيانات العميل
  static Map<String, String?> _extractCustomerData(Map<String, dynamic> json) {
    if (json['customerId'] is Map) {
      final customer = json['customerId'];
      return {
        'id': customer['_id']?.toString(),
        'name': customer['name']?.toString(),
        'phone': customer['phone']?.toString(),
        'email': customer['email']?.toString(),
      };
    }
    return {'id': '', 'name': 'عميل', 'phone': ''};
  }

  // ✅ استخراج بيانات السائق
  static Map<String, String?> _extractDriverData(Map<String, dynamic> json) {
    if (json['driverId'] is Map) {
      final driver = json['driverId'];
      return {
        'id': driver['_id']?.toString(),
        'name': driver['name']?.toString(),
      };
    }
    return {'id': null, 'name': null};
  }

  // ✅ إلى JSON للإرسال للـ API
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'orderNumber': orderNumber,
      'status': status,
      'serviceType': serviceType,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerEmail': customerEmail,
      'driverId': driverId,
      'driverName': driverName,
      'deliveryLocation': deliveryLocation.toJson(),
      'pricing': pricing.toJson(),
      'payment': payment.toJson(),
      'fuelDetails': fuelDetails?.toJson(),
      'vehicleInfo': vehicleInfo?.toJson(),
      'assignedToDriverAt': assignedToDriverAt?.toIso8601String(),
      'pickedUpAt': pickedUpAt?.toIso8601String(),
      'deliveredAt': deliveredAt?.toIso8601String(),
      'tracking': tracking.map((t) => t.toJson()).toList(),
      'customerNotes': customerNotes,
      'adminNotes': adminNotes,
      'supervisorNotes': supervisorNotes,
      'deliveryCode': deliveryCode,
      'approvedBy': approvedBy,
      'approvedAt': approvedAt?.toIso8601String(),
      'confirmedBy': confirmedBy,
      'confirmedAt': confirmedAt?.toIso8601String(),
    };
  }

  // ✅ دوال مساعدة
  bool get isFuelOrder => serviceType == 'fuel';
  bool get isPaid => payment.isPaid;
  double get totalAmount => pricing.finalPrice;
  String get orderSummary => description;

  // ✅ حالة الطلب بالعربية
  String get statusText {
    const statusMap = {
      'pending': 'معلق',
      'approved': 'مقبول',
      'waiting_payment': 'بانتظار الدفع',
      'processing': 'قيد المعالجة',
      'ready_for_delivery': 'جاهز للتوصيل',
      'assigned_to_driver': 'مخصص لك',
      'picked_up': 'تم الاستلام',
      'on_the_way': 'في الطريق',
      'in_transit': 'قيد التوصيل',
      'fueling': 'قيد التعبئة',
      'delivered': 'تم التسليم',
      'completed': 'مكتمل',
      'cancelled': 'ملغي',
    };
    return statusMap[status] ?? status;
  }

  // ✅ لون حالة الطلب
  Color get statusColor {
    const colorMap = {
      'pending': Colors.orange,
      'approved': Colors.blue,
      'waiting_payment': Colors.amber,
      'processing': Colors.blue,
      'ready_for_delivery': Colors.green,
      'assigned_to_driver': Colors.purple,
      'picked_up': Colors.indigo,
      'on_the_way': Colors.deepPurple,
      'in_transit': Colors.purpleAccent,
      'fueling': Colors.orange,
      'delivered': Colors.green,
      'completed': Colors.teal,
      'cancelled': Colors.red,
    };
    return colorMap[status] ?? Colors.grey;
  }

  // ✅ نسخ مع تحديث
  AssignedOrderModel copyWith({
    String? status,
    String? driverId,
    String? driverName,
    DateTime? pickedUpAt,
    DateTime? deliveredAt,
    String? deliveryCode,
    List<OrderTracking>? tracking,
    DateTime? assignedToDriverAt,
  }) {
    return AssignedOrderModel(
      id: id,
      orderNumber: orderNumber,
      status: status ?? this.status,
      serviceType: serviceType,
      description: description,
      createdAt: createdAt,
      updatedAt: updatedAt,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      customerEmail: customerEmail,
      driverId: driverId ?? this.driverId,
      driverName: driverName ?? this.driverName,
      deliveryLocation: deliveryLocation,
      pricing: pricing,
      payment: payment,
      fuelDetails: fuelDetails,
      vehicleInfo: vehicleInfo,
      assignedToDriverAt: assignedToDriverAt,
      pickedUpAt: pickedUpAt ?? this.pickedUpAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      tracking: tracking ?? this.tracking,
      customerNotes: customerNotes,
      adminNotes: adminNotes,
      supervisorNotes: supervisorNotes,
      deliveryCode: deliveryCode ?? this.deliveryCode,
      approvedBy: approvedBy,
      approvedAt: approvedAt,
      confirmedBy: confirmedBy,
      confirmedAt: confirmedAt,
    );
  }

  bool get canBeAccepted => status == 'ready_for_delivery' && driverId == null;

  bool get isAssignedToMe => driverId != null && status == 'assigned_to_driver';

  // ✅ هل يمكن استلامه؟
  bool get canBePickedUp => status == 'assigned_to_driver' && isPaid;

  // ✅ هل يمكن تسليمه؟
  bool get canBeDelivered =>
      (status == 'picked_up' ||
          status == 'on_the_way' ||
          status == 'in_transit') &&
      isPaid;
}

// ==================== FuelDetails ====================
class FuelDetails {
  final String fuelType;
  final double fuelLiters;
  final String? fuelTypeName;

  FuelDetails({
    required this.fuelType,
    required this.fuelLiters,
    this.fuelTypeName,
  });

  factory FuelDetails.fromJson(Map<String, dynamic> json) {
    return FuelDetails(
      fuelType: json['fuelType']?.toString() ?? '95',
      fuelLiters: (json['fuelLiters'] ?? json['liters'] ?? 0).toDouble(),
      fuelTypeName: json['fuelTypeName']?.toString() ??
          _getFuelTypeName(json['fuelType']),
    );
  }

  static String _getFuelTypeName(String? type) {
    switch (type) {
      case '91':
        return 'بنزين 91';
      case '95':
        return 'بنزين 95';
      case '98':
        return 'بنزين 98';
      case 'diesel':
        return 'ديزل';
      case 'premium_diesel':
        return 'ديزل ممتاز';
      default:
        return 'بنزين 95';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'fuelType': fuelType,
      'fuelLiters': fuelLiters,
      'fuelTypeName': fuelTypeName ?? _getFuelTypeName(fuelType),
    };
  }

  String get displayText {
    final name = fuelTypeName ?? _getFuelTypeName(fuelType);
    return '${fuelLiters.toStringAsFixed(1)} لتر $name';
  }
}

// ==================== VehicleInfo ====================
class VehicleInfo {
  final String type;
  final String model;
  final String licensePlate;
  final String color;

  VehicleInfo({
    required this.type,
    required this.model,
    required this.licensePlate,
    required this.color,
  });

  factory VehicleInfo.fromJson(Map<String, dynamic> json) {
    return VehicleInfo(
      type: json['type']?.toString() ?? 'سيارة',
      model: json['model']?.toString() ?? '',
      licensePlate: json['licensePlate']?.toString() ?? '',
      color: json['color']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'model': model,
      'licensePlate': licensePlate,
      'color': color,
    };
  }

  bool get hasInfo =>
      type.isNotEmpty || model.isNotEmpty || licensePlate.isNotEmpty;

  String get displayText {
    final parts = <String>[];
    if (type.isNotEmpty) parts.add(type);
    if (model.isNotEmpty) parts.add(model);
    if (color.isNotEmpty) parts.add(color);
    if (licensePlate.isNotEmpty) parts.add('($licensePlate)');

    return parts.join(' ');
  }
}

// ==================== OrderPricing ====================
class OrderPricing {
  final double estimatedPrice;
  final double finalPrice;
  final double fuelPricePerLiter;
  final double serviceFee;
  final bool priceVisible;
  final DateTime? priceSetAt;

  OrderPricing({
    this.estimatedPrice = 0,
    this.finalPrice = 0,
    this.fuelPricePerLiter = 0,
    this.serviceFee = 0,
    this.priceVisible = false,
    this.priceSetAt,
  });

  factory OrderPricing.fromJson(Map<String, dynamic> json) {
    return OrderPricing(
      estimatedPrice: (json['estimatedPrice'] ?? 0).toDouble(),
      finalPrice: (json['finalPrice'] ?? 0).toDouble(),
      fuelPricePerLiter: (json['fuelPricePerLiter'] ?? 0).toDouble(),
      serviceFee: (json['serviceFee'] ?? 0).toDouble(),
      priceVisible: json['priceVisible'] ?? false,
      priceSetAt: json['priceSetAt'] != null
          ? DateTime.parse(json['priceSetAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'estimatedPrice': estimatedPrice,
      'finalPrice': finalPrice,
      'fuelPricePerLiter': fuelPricePerLiter,
      'serviceFee': serviceFee,
      'priceVisible': priceVisible,
      'priceSetAt': priceSetAt?.toIso8601String(),
    };
  }

  String get displayPrice {
    if (finalPrice > 0 && priceVisible) {
      return '${finalPrice.toStringAsFixed(2)} ر.س';
    } else if (estimatedPrice > 0) {
      return '~ ${estimatedPrice.toStringAsFixed(2)} ر.س';
    }
    return 'يحدد لاحقاً';
  }
}

// ==================== OrderPayment ====================
class OrderPayment {
  final String status;
  final PaymentProof? proof;

  OrderPayment({
    required this.status,
    this.proof,
  });

  factory OrderPayment.fromJson(Map<String, dynamic> json) {
    return OrderPayment(
      status: json['status']?.toString() ?? 'pending',
      proof:
          json['proof'] != null ? PaymentProof.fromJson(json['proof']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'proof': proof?.toJson(),
    };
  }

  bool get isPaid => status == 'verified' || status == 'paid';
  bool get needsProof => status == 'waiting_proof';

  String get statusText {
    const statusMap = {
      'pending': 'بانتظار الدفع',
      'waiting_proof': 'بانتظار إثبات الدفع',
      'verifying': 'قيد التحقق',
      'verified': 'تم التحقق',
      'paid': 'مدفوع',
      'failed': 'فشل الدفع',
    };
    return statusMap[status] ?? status;
  }
}

// ==================== PaymentProof ====================
class PaymentProof {
  final String image;
  final String bankName;
  final String accountNumber;
  final double amount;
  final DateTime? verifiedAt;
  final String? verifiedBy;

  PaymentProof({
    required this.image,
    required this.bankName,
    required this.accountNumber,
    required this.amount,
    this.verifiedAt,
    this.verifiedBy,
  });

  factory PaymentProof.fromJson(Map<String, dynamic> json) {
    return PaymentProof(
      image: json['image']?.toString() ?? '',
      bankName: json['bankName']?.toString() ?? '',
      accountNumber: json['accountNumber']?.toString() ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      verifiedAt: json['verifiedAt'] != null
          ? DateTime.parse(json['verifiedAt'].toString())
          : null,
      verifiedBy: json['verifiedBy']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'image': image,
      'bankName': bankName,
      'accountNumber': accountNumber,
      'amount': amount,
      'verifiedAt': verifiedAt?.toIso8601String(),
      'verifiedBy': verifiedBy,
    };
  }
}

// ==================== OrderTracking ====================
class OrderTracking {
  final String status;
  final LocationModel? location;
  final String? note;
  final DateTime timestamp;

  OrderTracking({
    required this.status,
    this.location,
    this.note,
    required this.timestamp,
  });

  factory OrderTracking.fromJson(Map<String, dynamic> json) {
    return OrderTracking(
      status: json['status']?.toString() ?? '',
      location: json['location'] != null
          ? LocationModel.fromJson(json['location'])
          : null,
      note: json['note']?.toString(),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'location': location?.toJson(),
      'note': note,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

// ==================== API Response Models ====================

// 📦 نموذج استجابة لوحة السائق
class DriverDashboardResponse {
  final bool success;
  final String? error;
  final DriverDashboardData? dashboard;

  DriverDashboardResponse({
    required this.success,
    this.error,
    this.dashboard,
  });

  factory DriverDashboardResponse.fromJson(Map<String, dynamic> json) {
    return DriverDashboardResponse(
      success: json['success'] ?? false,
      error: json['error']?.toString(),
      dashboard: json['dashboard'] != null
          ? DriverDashboardData.fromJson(json['dashboard'])
          : null,
    );
  }
}

class DriverDashboardData {
  final DashboardStats stats;
  final DashboardAvailable available;
  final DashboardActive active;

  DriverDashboardData({
    required this.stats,
    required this.available,
    required this.active,
  });

  factory DriverDashboardData.fromJson(Map<String, dynamic> json) {
    return DriverDashboardData(
      stats: DashboardStats.fromJson(json['stats'] ?? {}),
      available: DashboardAvailable.fromJson(json['available'] ?? {}),
      active: DashboardActive.fromJson(json['active'] ?? {}),
    );
  }
}

class DashboardStats {
  final int totalOrders;
  final int completedOrders;
  final int activeOrders;
  final int totalFuelOrders;
  final int completedFuelOrders;
  final double earnings;

  DashboardStats({
    required this.totalOrders,
    required this.completedOrders,
    required this.activeOrders,
    required this.totalFuelOrders,
    required this.completedFuelOrders,
    required this.earnings,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalOrders: json['totalOrders'] ?? 0,
      completedOrders: json['completedOrders'] ?? 0,
      activeOrders: json['activeOrders'] ?? 0,
      totalFuelOrders: json['totalFuelOrders'] ?? 0,
      completedFuelOrders: json['completedFuelOrders'] ?? 0,
      earnings: (json['earnings'] ?? 0).toDouble(),
    );
  }
}

class DashboardAvailable {
  final List<AssignedOrderModel> orders;
  final List<AssignedOrderModel> fuelOrders;

  DashboardAvailable({
    required this.orders,
    required this.fuelOrders,
  });

  factory DashboardAvailable.fromJson(Map<String, dynamic> json) {
    final orders = (json['orders'] as List? ?? [])
        .map((order) => AssignedOrderModel.fromJson(order))
        .toList();

    final fuelOrders = (json['fuelOrders'] as List? ?? [])
        .map((order) => AssignedOrderModel.fromJson(order))
        .toList();

    return DashboardAvailable(
      orders: orders,
      fuelOrders: fuelOrders,
    );
  }
}

class DashboardActive {
  final List<AssignedOrderModel> orders;
  final List<AssignedOrderModel> fuelOrders;

  DashboardActive({
    required this.orders,
    required this.fuelOrders,
  });

  factory DashboardActive.fromJson(Map<String, dynamic> json) {
    final orders = (json['orders'] as List? ?? [])
        .map((order) => AssignedOrderModel.fromJson(order))
        .toList();

    final fuelOrders = (json['fuelOrders'] as List? ?? [])
        .map((order) => AssignedOrderModel.fromJson(order))
        .toList();

    return DashboardActive(
      orders: orders,
      fuelOrders: fuelOrders,
    );
  }
}

// 📊 نموذج استجابة الطلبات المتاحة
class AvailableOrdersResponse {
  final bool success;
  final String? error;
  final List<AssignedOrderModel> orders;
  final Map<String, dynamic>? pagination;

  AvailableOrdersResponse({
    required this.success,
    this.error,
    required this.orders,
    this.pagination,
  });

  factory AvailableOrdersResponse.fromJson(Map<String, dynamic> json) {
    final orders = (json['orders'] as List? ?? [])
        .map((order) => AssignedOrderModel.fromJson(order))
        .toList();

    return AvailableOrdersResponse(
      success: json['success'] ?? false,
      error: json['error']?.toString(),
      orders: orders,
      pagination: json['pagination'] != null
          ? Map<String, dynamic>.from(json['pagination'])
          : null,
    );
  }
}

// 🚗 نموذج استجابة الطلبات النشطة
class ActiveOrdersResponse {
  final bool success;
  final String? error;
  final List<AssignedOrderModel> orders;

  ActiveOrdersResponse({
    required this.success,
    this.error,
    required this.orders,
  });

  factory ActiveOrdersResponse.fromJson(Map<String, dynamic> json) {
    final orders = (json['orders'] as List? ?? [])
        .map((order) => AssignedOrderModel.fromJson(order))
        .toList();

    return ActiveOrdersResponse(
      success: json['success'] ?? false,
      error: json['error']?.toString(),
      orders: orders,
    );
  }
}

// ✅ نموذج استجابة قبول الطلب
class AcceptOrderResponse {
  final bool success;
  final String? error;
  final String? message;
  final AssignedOrderModel? order;

  AcceptOrderResponse({
    required this.success,
    this.error,
    this.message,
    this.order,
  });

  factory AcceptOrderResponse.fromJson(Map<String, dynamic> json) {
    return AcceptOrderResponse(
      success: json['success'] ?? false,
      error: json['error']?.toString(),
      message: json['message']?.toString(),
      order: json['order'] != null
          ? AssignedOrderModel.fromJson(json['order'])
          : null,
    );
  }
}

// 📍 نموذج استجابة تحديث الموقع
class UpdateLocationResponse {
  final bool success;
  final String? error;
  final String? message;
  final Map<String, dynamic>? location;

  UpdateLocationResponse({
    required this.success,
    this.error,
    this.message,
    this.location,
  });

  factory UpdateLocationResponse.fromJson(Map<String, dynamic> json) {
    return UpdateLocationResponse(
      success: json['success'] ?? false,
      error: json['error']?.toString(),
      message: json['message']?.toString(),
      location: json['location'] != null
          ? Map<String, dynamic>.from(json['location'])
          : null,
    );
  }
}

// 🎯 نموذج استجابة تحديث حالة الطلب
class UpdateOrderStatusResponse {
  final bool success;
  final String? error;
  final String? message;
  final AssignedOrderModel? order;

  UpdateOrderStatusResponse({
    required this.success,
    this.error,
    this.message,
    this.order,
  });

  factory UpdateOrderStatusResponse.fromJson(Map<String, dynamic> json) {
    return UpdateOrderStatusResponse(
      success: json['success'] ?? false,
      error: json['error']?.toString(),
      message: json['message']?.toString(),
      order: json['order'] != null
          ? AssignedOrderModel.fromJson(json['order'])
          : null,
    );
  }
}

// 💰 نموذج استجابة أرباح السائق
class DriverEarningsResponse {
  final bool success;
  final String? error;
  final double totalEarnings;
  final int completedOrders;
  final double rating;
  final double orderEarnings;
  final double tips;
  final double deductions;
  final List<Map<String, dynamic>> chartData;

  DriverEarningsResponse({
    required this.success,
    this.error,
    required this.totalEarnings,
    required this.completedOrders,
    required this.rating,
    required this.orderEarnings,
    required this.tips,
    required this.deductions,
    required this.chartData,
  });

  factory DriverEarningsResponse.fromJson(Map<String, dynamic> json) {
    final chartData = (json['chartData'] as List? ?? [])
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    return DriverEarningsResponse(
      success: json['success'] ?? false,
      error: json['error']?.toString(),
      totalEarnings: (json['totalEarnings'] ?? 0).toDouble(),
      completedOrders: json['completedOrders'] ?? 0,
      rating: (json['rating'] ?? 0).toDouble(),
      orderEarnings: (json['orderEarnings'] ?? 0).toDouble(),
      tips: (json['tips'] ?? 0).toDouble(),
      deductions: (json['deductions'] ?? 0).toDouble(),
      chartData: chartData,
    );
  }
}

// 📊 نموذج استجابة إحصائيات السائق
class DriverStatsResponse {
  final bool success;
  final String? error;
  final DriverStatsData stats;

  DriverStatsResponse({
    required this.success,
    this.error,
    required this.stats,
  });

  factory DriverStatsResponse.fromJson(Map<String, dynamic> json) {
    return DriverStatsResponse(
      success: json['success'] ?? false,
      error: json['error']?.toString(),
      stats: DriverStatsData.fromJson(json['stats'] ?? {}),
    );
  }
}

class DriverStatsData {
  final DriverPeriodStats overall;
  final DriverPeriodStats weekly;
  final DriverPeriodStats monthly;

  DriverStatsData({
    required this.overall,
    required this.weekly,
    required this.monthly,
  });

  factory DriverStatsData.fromJson(Map<String, dynamic> json) {
    return DriverStatsData(
      overall: DriverPeriodStats.fromJson(json['overall'] ?? {}),
      weekly: DriverPeriodStats.fromJson(json['weekly'] ?? {}),
      monthly: DriverPeriodStats.fromJson(json['monthly'] ?? {}),
    );
  }
}

class DriverPeriodStats {
  final int totalOrders;
  final int completedOrders;
  final int cancelledOrders;
  final double totalEarnings;
  final double rating;
  final int ratingCount;
  final double totalDistance;

  DriverPeriodStats({
    required this.totalOrders,
    required this.completedOrders,
    required this.cancelledOrders,
    required this.totalEarnings,
    required this.rating,
    required this.ratingCount,
    required this.totalDistance,
  });

  factory DriverPeriodStats.fromJson(Map<String, dynamic> json) {
    return DriverPeriodStats(
      totalOrders: json['totalOrders'] ?? 0,
      completedOrders: json['completedOrders'] ?? 0,
      cancelledOrders: json['cancelledOrders'] ?? 0,
      totalEarnings: (json['totalEarnings'] ?? 0).toDouble(),
      rating: (json['rating'] ?? 0).toDouble(),
      ratingCount: json['ratingCount'] ?? 0,
      totalDistance: (json['totalDistance'] ?? 0).toDouble(),
    );
  }
}

// ==================== Helper Functions ====================

class AssignedOrderConverter {
  // ✅ تحويل من استجابة الـ API الحقيقية
  static List<AssignedOrderModel> fromApiResponse(
      Map<String, dynamic> response) {
    if (response['success'] == true) {
      final orders = response['data']?['orders'] ?? response['orders'] ?? [];
      return (orders as List)
          .map((order) => AssignedOrderModel.fromJson(order))
          .toList();
    }
    return [];
  }

  // ✅ تحويل من لوحة السائق
  static List<AssignedOrderModel> fromDashboardResponse(
      Map<String, dynamic> response) {
    final orders = <AssignedOrderModel>[];

    if (response['success'] == true) {
      final dashboard = response['dashboard'];
      if (dashboard != null) {
        // الطلبات المتاحة
        final availableOrders = dashboard['available']?['orders'] ?? [];
        orders.addAll(_parseOrdersList(availableOrders));

        // طلبات الوقود المتاحة
        final availableFuelOrders = dashboard['available']?['fuelOrders'] ?? [];
        orders.addAll(_parseOrdersList(availableFuelOrders));

        // الطلبات النشطة
        final activeOrders = dashboard['active']?['orders'] ?? [];
        orders.addAll(_parseOrdersList(activeOrders));

        // طلبات الوقود النشطة
        final activeFuelOrders = dashboard['active']?['fuelOrders'] ?? [];
        orders.addAll(_parseOrdersList(activeFuelOrders));
      }
    }

    return orders;
  }

  static List<AssignedOrderModel> _parseOrdersList(List ordersList) {
    return ordersList
        .whereType<Map<String, dynamic>>()
        .map((order) => AssignedOrderModel.fromJson(order))
        .toList();
  }

  // ✅ إنشاء بيانات تجريبية (للاختبار فقط)
  static AssignedOrderModel createMockOrder(int index) {
    final now = DateTime.now();
    final fuelTypes = ['91', '95', '98', 'diesel'];
    final fuelType = fuelTypes[index % fuelTypes.length];

    return AssignedOrderModel(
      id: 'order_mock_${now.millisecondsSinceEpoch}_$index',
      orderNumber:
          'ORD${now.millisecondsSinceEpoch.toString().substring(8)}${index.toString().padLeft(3, '0')}',
      status: _getMockStatus(index),
      serviceType: 'fuel',
      description: 'توصيل وقود $fuelType',
      createdAt: now.subtract(Duration(hours: index)),
      updatedAt: now.subtract(Duration(minutes: index * 10)),
      customerId: 'cust_mock_$index',
      customerName: _getMockCustomerName(index),
      customerPhone: '05123456${index.toString().padLeft(2, '0')}',
      customerEmail: 'customer$index@example.com',
      driverId: index > 5 ? 'driver_mock_123' : '',
      driverName: index > 5 ? 'السائق أحمد' : null,
      deliveryLocation: LocationModel(
        lat: 24.7136 + (index * 0.01),
        lng: 46.6753 + (index * 0.01),
        address: _getMockAddress(index),
      ),
      pricing: OrderPricing(
        estimatedPrice: 150.0 + (index * 20),
        finalPrice: 180.0 + (index * 20),
        fuelPricePerLiter: 2.25,
        serviceFee: 25.0,
        priceVisible: true,
      ),
      payment: OrderPayment(
        status: index.isEven ? 'verified' : 'pending',
      ),
      fuelDetails: FuelDetails(
        fuelType: fuelType,
        fuelLiters: 20.0 + (index * 10),
        fuelTypeName: _getFuelTypeName(fuelType),
      ),
      vehicleInfo: VehicleInfo(
        type: 'سيارة',
        model: 'كامري',
        licensePlate: 'أ ب ج ${index * 111}',
        color: 'أبيض',
      ),
      assignedToDriverAt:
          index > 5 ? now.subtract(Duration(minutes: 30 * index)) : null,
      pickedUpAt:
          index > 7 ? now.subtract(Duration(minutes: 15 * index)) : null,
      deliveredAt:
          index > 9 ? now.subtract(Duration(minutes: 5 * index)) : null,
      tracking: _createMockTracking(index),
      customerNotes: index.isEven ? 'يرجى التسليم قبل الساعة 5 مساءً' : null,
    );
  }

  static String _getMockStatus(int index) {
    final statuses = [
      'ready_for_delivery',
      'ready_for_delivery',
      'assigned_to_driver',
      'picked_up',
      'on_the_way',
      'delivered',
      'completed',
      'ready_for_delivery',
      'assigned_to_driver',
      'picked_up',
    ];
    return statuses[index % statuses.length];
  }

  static String _getMockCustomerName(int index) {
    final names = [
      'محمد أحمد',
      'أحمد سالم',
      'سعود عبدالله',
      'فهد خالد',
      'خالد محمد'
    ];
    return names[index % names.length];
  }

  static String _getMockAddress(int index) {
    final addresses = [
      'الرياض - حي النخيل - شارع الملك فهد',
      'الرياض - حي العليا - شارع العروبة',
      'الرياض - حي الملز - شارع الريل',
      'الرياض - حي العزيزية - شارع الثلاثين',
      'الرياض - حي السويدي - شارع الشيخ حسن',
    ];
    return addresses[index % addresses.length];
  }

  static String _getFuelTypeName(String type) {
    switch (type) {
      case '91':
        return 'بنزين 91';
      case '95':
        return 'بنزين 95';
      case '98':
        return 'بنزين 98';
      case 'diesel':
        return 'ديزل';
      default:
        return 'بنزين 95';
    }
  }

  static List<OrderTracking> _createMockTracking(int index) {
    final now = DateTime.now();
    final trackings = <OrderTracking>[];

    if (index > 2) {
      trackings.add(OrderTracking(
        status: 'assigned_to_driver',
        note: 'تم تعيين الطلب للسائق',
        timestamp: now.subtract(Duration(minutes: 30 * index)),
      ));
    }

    if (index > 4) {
      trackings.add(OrderTracking(
        status: 'picked_up',
        note: 'تم استلام الوقود من المحطة',
        timestamp: now.subtract(Duration(minutes: 20 * index)),
      ));
    }

    if (index > 6) {
      trackings.add(OrderTracking(
        status: 'on_the_way',
        note: 'في الطريق إلى العميل',
        timestamp: now.subtract(Duration(minutes: 10 * index)),
      ));
    }

    return trackings;
  }
}

// ==================== Extensions ====================

extension AssignedOrderExtension on AssignedOrderModel {
  // ✅ معلومات مختصرة للعرض
  Map<String, dynamic> get summaryInfo {
    return {
      'id': id,
      'orderNumber': orderNumber,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'address': deliveryLocation.address,
      'status': statusText,
      'statusColor': statusColor,
      'totalAmount': totalAmount,
      'isFuelOrder': isFuelOrder,
      'fuelType': fuelDetails?.fuelType,
      'fuelLiters': fuelDetails?.fuelLiters,
      'canAccept': canBeAccepted,
      'canPickUp': canBePickedUp,
      'canDeliver': canBeDelivered,
      'isAssignedToMe': isAssignedToMe,
      'isPaid': isPaid,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  // ✅ معلومات التتبع
  List<Map<String, dynamic>> get trackingInfo {
    return tracking.map((track) {
      return {
        'status': track.status,
        'statusText': _getTrackingStatusText(track.status),
        'note': track.note,
        'timestamp': track.timestamp,
        'timeAgo': _getTimeAgo(track.timestamp),
        'location': track.location?.address,
      };
    }).toList();
  }

  String _getTrackingStatusText(String status) {
    const statusMap = {
      'pending': 'معلق',
      'approved': 'مقبول',
      'assigned_to_driver': 'مخصص للسائق',
      'picked_up': 'تم الاستلام',
      'on_the_way': 'في الطريق',
      'in_transit': 'قيد التوصيل',
      'fueling': 'قيد التعبئة',
      'delivered': 'تم التسليم',
      'completed': 'مكتمل',
    };
    return statusMap[status] ?? status;
  }

  String _getTimeAgo(DateTime time) {
    final duration = DateTime.now().difference(time);

    if (duration.inDays > 0) {
      return '${duration.inDays} يوم';
    } else if (duration.inHours > 0) {
      return '${duration.inHours} ساعة';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes} دقيقة';
    }
    return 'الآن';
  }

  // ✅ معلومات الدفع
  Map<String, dynamic> get paymentInfo {
    return {
      'status': payment.status,
      'statusText': payment.statusText,
      'isPaid': payment.isPaid,
      'needsProof': payment.needsProof,
      'proof': payment.proof?.toJson(),
    };
  }

  // ✅ معلومات الشحن
  Map<String, dynamic> get shippingInfo {
    return {
      'address': deliveryLocation.address,
      'lat': deliveryLocation.lat,
      'lng': deliveryLocation.lng,
      'contactName': customerName,
      'contactPhone': customerPhone,
      'notes': customerNotes,
      'vehicleInfo': vehicleInfo?.displayText,
    };
  }

  // ✅ معلومات الفاتورة
  Map<String, dynamic> get invoiceInfo {
    final items = <Map<String, dynamic>>[];

    if (isFuelOrder && fuelDetails != null) {
      items.add({
        'item': fuelDetails!.fuelTypeName ?? fuelDetails!.fuelType,
        'quantity': fuelDetails!.fuelLiters,
        'unit': 'لتر',
        'unitPrice': pricing.fuelPricePerLiter,
        'total': fuelDetails!.fuelLiters * pricing.fuelPricePerLiter,
      });
    } else {
      items.add({
        'item': description,
        'quantity': 1,
        'unit': 'خدمة',
        'unitPrice': pricing.finalPrice - pricing.serviceFee,
        'total': pricing.finalPrice - pricing.serviceFee,
      });
    }

    items.add({
      'item': 'رسوم التوصيل',
      'quantity': 1,
      'unit': 'خدمة',
      'unitPrice': pricing.serviceFee,
      'total': pricing.serviceFee,
    });

    return {
      'invoiceNumber': orderNumber,
      'date': createdAt,
      'customer': {
        'name': customerName,
        'phone': customerPhone,
        'email': customerEmail,
      },
      'items': items,
      'subtotal': pricing.finalPrice - pricing.serviceFee,
      'deliveryFee': pricing.serviceFee,
      'total': pricing.finalPrice,
      'paymentStatus': payment.statusText,
      'deliveryStatus': statusText,
      'notes': customerNotes,
    };
  }

  // ✅ تحديث الحالة مع التتبع
  AssignedOrderModel updateWithStatus(String newStatus,
      {String? note, LocationModel? location}) {
    final newTracking = List<OrderTracking>.from(tracking);
    newTracking.add(OrderTracking(
      status: newStatus,
      note: note,
      location: location,
      timestamp: DateTime.now(),
    ));

    // تحديث التواريخ الخاصة
    DateTime? newPickedUpAt = pickedUpAt;
    DateTime? newDeliveredAt = deliveredAt;

    if (newStatus == 'picked_up' && pickedUpAt == null) {
      newPickedUpAt = DateTime.now();
    } else if ((newStatus == 'delivered' || newStatus == 'completed') &&
        deliveredAt == null) {
      newDeliveredAt = DateTime.now();
    }

    return copyWith(
      status: newStatus,
      pickedUpAt: newPickedUpAt,
      deliveredAt: newDeliveredAt,
      tracking: newTracking,
    );
  }

  // ✅ قبول الطلب
  AssignedOrderModel acceptOrder(String driverId, String driverName) {
    return copyWith(
      status: 'assigned_to_driver',
      driverId: driverId,
      driverName: driverName,
      assignedToDriverAt: DateTime.now(),
    ).updateWithStatus(
      'assigned_to_driver',
      note: 'تم قبول الطلب من قبل السائق',
    );
  }

  // ✅ استلام الطلب
  AssignedOrderModel pickUpOrder({LocationModel? location}) {
    return updateWithStatus(
      'picked_up',
      note: 'تم استلام الطلب',
      location: location,
    );
  }

  // ✅ بدء التوصيل
  AssignedOrderModel startDelivery({LocationModel? location}) {
    return updateWithStatus(
      'on_the_way',
      note: 'بدأ التوصيل',
      location: location,
    );
  }

  // ✅ تسليم الطلب
  AssignedOrderModel deliverOrder({String? code}) {
    final deliveryCode = code ?? _generateDeliveryCode();
    return copyWith(
      deliveryCode: deliveryCode,
    ).updateWithStatus(
      'delivered',
      note: 'تم التسليم - رمز التحقق: $deliveryCode',
    );
  }

  // ✅ إنشاء رمز تسليم
  String _generateDeliveryCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    final code = StringBuffer();

    for (int i = 0; i < 6; i++) {
      code.write(chars[(random + i) % chars.length]);
    }

    return code.toString();
  }
}

// 🎯 موديل لطلبات السائق
class DriverOrdersCollection {
  final List<AssignedOrderModel> available;
  final List<AssignedOrderModel> active;
  final List<AssignedOrderModel> completed;
  final int totalAvailable;
  final int totalActive;
  final int totalCompleted;
  final DateTime lastUpdated;

  DriverOrdersCollection({
    required this.available,
    required this.active,
    required this.completed,
    required this.totalAvailable,
    required this.totalActive,
    required this.totalCompleted,
    required this.lastUpdated,
  });

  factory DriverOrdersCollection.fromApiResponse(
      Map<String, dynamic> response) {
    return DriverOrdersCollection(
      available: AssignedOrderConverter.fromApiResponse(response),
      active: [],
      completed: [],
      totalAvailable: response['data']?['total'] ?? 0,
      totalActive: 0,
      totalCompleted: 0,
      lastUpdated: DateTime.now(),
    );
  }

  factory DriverOrdersCollection.fromDashboardResponse(
      Map<String, dynamic> response) {
    final orders = AssignedOrderConverter.fromDashboardResponse(response);

    final available =
        orders.where((order) => order.status == 'ready_for_delivery').toList();
    final active = orders
        .where((order) => [
              'assigned_to_driver',
              'picked_up',
              'on_the_way',
              'in_transit',
              'fueling'
            ].contains(order.status))
        .toList();
    final completed = orders
        .where((order) => ['delivered', 'completed'].contains(order.status))
        .toList();

    return DriverOrdersCollection(
      available: available,
      active: active,
      completed: completed,
      totalAvailable: available.length,
      totalActive: active.length,
      totalCompleted: completed.length,
      lastUpdated: DateTime.now(),
    );
  }

  // ✅ جميع الطلبات
  List<AssignedOrderModel> get allOrders =>
      [...available, ...active, ...completed];

  // ✅ إحصائيات
  Map<String, dynamic> get stats {
    return {
      'available': totalAvailable,
      'active': totalActive,
      'completed': totalCompleted,
      'total': totalAvailable + totalActive + totalCompleted,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  // ✅ تحديث الطلب
  DriverOrdersCollection updateOrder(AssignedOrderModel updatedOrder) {
    final newAvailable = List<AssignedOrderModel>.from(available);
    final newActive = List<AssignedOrderModel>.from(active);
    final newCompleted = List<AssignedOrderModel>.from(completed);

    // إزالة من أي قائمة
    newAvailable.removeWhere((order) => order.id == updatedOrder.id);
    newActive.removeWhere((order) => order.id == updatedOrder.id);
    newCompleted.removeWhere((order) => order.id == updatedOrder.id);

    // إضافة للقائمة المناسبة
    if (updatedOrder.status == 'ready_for_delivery') {
      newAvailable.add(updatedOrder);
    } else if ([
      'assigned_to_driver',
      'picked_up',
      'on_the_way',
      'in_transit',
      'fueling'
    ].contains(updatedOrder.status)) {
      newActive.add(updatedOrder);
    } else if (['delivered', 'completed'].contains(updatedOrder.status)) {
      newCompleted.add(updatedOrder);
    }

    return DriverOrdersCollection(
      available: newAvailable,
      active: newActive,
      completed: newCompleted,
      totalAvailable: newAvailable.length,
      totalActive: newActive.length,
      totalCompleted: newCompleted.length,
      lastUpdated: DateTime.now(),
    );
  }

  // ✅ إضافة طلب جديد
  DriverOrdersCollection addOrder(AssignedOrderModel newOrder) {
    if (allOrders.any((order) => order.id == newOrder.id)) {
      return updateOrder(newOrder);
    }

    return updateOrder(newOrder);
  }
}
