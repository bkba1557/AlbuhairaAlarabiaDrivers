// // lib/data/models/order_model.dart
// import 'package:delivery_app/data/models/location_model.dart';
// import 'package:flutter/material.dart';

// class OrderModel {
//   final String id;
//   final String orderNumber;
//   final String customerId;
//   final String? driverId;
//   final String serviceType;
//   final String description;
//   final LocationModel pickupLocation;
//   final LocationModel deliveryLocation;
//   final OrderPricing pricing;
//   final OrderPayment payment;
//   final String status;
//   final String? deliveryCode;
//   final FuelDetails? fuelDetails;
//   final DateTime createdAt;
//   final DateTime? approvedAt;
//   final DateTime? assignedToDriverAt;
//   final DateTime? pickedUpAt;
//   final DateTime? deliveredAt;
//   final List<OrderTracking> tracking;

//   OrderModel({
//     required this.id,
//     required this.orderNumber,
//     required this.customerId,
//     this.driverId,
//     required this.serviceType,
//     required this.description,
//     required this.pickupLocation,
//     required this.deliveryLocation,
//     required this.pricing,
//     required this.payment,
//     required this.status,
//     this.deliveryCode,
//     this.fuelDetails,
//     required this.createdAt,
//     this.approvedAt,
//     this.assignedToDriverAt,
//     this.pickedUpAt,
//     this.deliveredAt,
//     required this.tracking,
//   });

//   factory OrderModel.fromJson(Map<String, dynamic> json) {
//     return OrderModel(
//       id: json['_id'] ?? json['id'] ?? '',
//       orderNumber: json['orderNumber'] ?? '#0000',
//       customerId: json['customerId'] is String 
//           ? json['customerId'] 
//           : json['customerId']?['_id'] ?? '',
//       driverId: json['driverId'] is String 
//           ? json['driverId'] 
//           : json['driverId']?['_id'],
//       serviceType: json['serviceType'] ?? 'fuel',
//       description: json['description'] ?? '',
//       pickupLocation: LocationModel.fromJson(json['pickupLocation'] ?? {}),
//       deliveryLocation: LocationModel.fromJson(json['deliveryLocation'] ?? {}),
//       pricing: OrderPricing.fromJson(json['pricing'] ?? {}),
//       payment: OrderPayment.fromJson(json['payment'] ?? {}),
//       status: json['status'] ?? 'pending',
//       deliveryCode: json['deliveryCode'],
//       fuelDetails: json['fuelDetails'] != null 
//           ? FuelDetails.fromJson(json['fuelDetails']) 
//           : null,
//       createdAt: json['createdAt'] != null 
//           ? DateTime.parse(json['createdAt']) 
//           : DateTime.now(),
//       approvedAt: json['approvedAt'] != null ? DateTime.parse(json['approvedAt']) : null,
//       assignedToDriverAt: json['assignedToDriverAt'] != null ? DateTime.parse(json['assignedToDriverAt']) : null,
//       pickedUpAt: json['pickedUpAt'] != null ? DateTime.parse(json['pickedUpAt']) : null,
//       deliveredAt: json['deliveredAt'] != null ? DateTime.parse(json['deliveredAt']) : null,
//       tracking: (json['tracking'] as List? ?? [])
//           .map((track) => OrderTracking.fromJson(track ?? {}))
//           .toList(),
//     );
//   }

//   // ✅ دالة copyWith المطلوبة
//   OrderModel copyWith({
//     String? id,
//     String? orderNumber,
//     String? customerId,
//     String? driverId,
//     String? serviceType,
//     String? description,
//     LocationModel? pickupLocation,
//     LocationModel? deliveryLocation,
//     OrderPricing? pricing,
//     OrderPayment? payment,
//     String? status,
//     String? deliveryCode,
//     FuelDetails? fuelDetails,
//     DateTime? createdAt,
//     DateTime? approvedAt,
//     DateTime? assignedToDriverAt,
//     DateTime? pickedUpAt,
//     DateTime? deliveredAt,
//     List<OrderTracking>? tracking,
//   }) {
//     return OrderModel(
//       id: id ?? this.id,
//       orderNumber: orderNumber ?? this.orderNumber,
//       customerId: customerId ?? this.customerId,
//       driverId: driverId ?? this.driverId,
//       serviceType: serviceType ?? this.serviceType,
//       description: description ?? this.description,
//       pickupLocation: pickupLocation ?? this.pickupLocation,
//       deliveryLocation: deliveryLocation ?? this.deliveryLocation,
//       pricing: pricing ?? this.pricing,
//       payment: payment ?? this.payment,
//       status: status ?? this.status,
//       deliveryCode: deliveryCode ?? this.deliveryCode,
//       fuelDetails: fuelDetails ?? this.fuelDetails,
//       createdAt: createdAt ?? this.createdAt,
//       approvedAt: approvedAt ?? this.approvedAt,
//       assignedToDriverAt: assignedToDriverAt ?? this.assignedToDriverAt,
//       pickedUpAt: pickedUpAt ?? this.pickedUpAt,
//       deliveredAt: deliveredAt ?? this.deliveredAt,
//       tracking: tracking ?? this.tracking,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'orderNumber': orderNumber,
//       'customerId': customerId,
//       'driverId': driverId,
//       'serviceType': serviceType,
//       'description': description,
//       'pickupLocation': pickupLocation.toJson(),
//       'deliveryLocation': deliveryLocation.toJson(),
//       'pricing': pricing.toJson(),
//       'payment': payment.toJson(),
//       'status': status,
//       'deliveryCode': deliveryCode,
//       'fuelDetails': fuelDetails?.toJson(),
//       'createdAt': createdAt.toIso8601String(),
//       'approvedAt': approvedAt?.toIso8601String(),
//       'assignedToDriverAt': assignedToDriverAt?.toIso8601String(),
//       'pickedUpAt': pickedUpAt?.toIso8601String(),
//       'deliveredAt': deliveredAt?.toIso8601String(),
//       'tracking': tracking.map((track) => track.toJson()).toList(),
//     };
//   }

//   String get statusText {
//     const statusMap = {
//       'pending': 'معلق',
//       'approved': 'مقبول',
//       'waiting_payment': 'بانتظار الدفع',
//       'processing': 'قيد المعالجة',
//       'ready_for_delivery': 'جاهز للتوصيل',
//       'assigned_to_driver': 'مخصص للسائق',
//       'picked_up': 'تم الاستلام',
//       'in_transit': 'قيد التوصيل',
//       'delivered': 'تم التسليم',
//       'completed': 'مكتمل',
//       'cancelled': 'ملغي',
//     };
//     return statusMap[status] ?? status;
//   }

//   Color get statusColor {
//     const colorMap = {
//       'pending': Colors.orange,
//       'approved': Colors.blue,
//       'waiting_payment': Colors.amber,
//       'processing': Colors.blue,
//       'ready_for_delivery': Colors.green,
//       'assigned_to_driver': Colors.purple,
//       'picked_up': Colors.indigo,
//       'in_transit': Colors.deepPurple,
//       'delivered': Colors.green,
//       'completed': Colors.green,
//       'cancelled': Colors.red,
//     };
//     return colorMap[status] ?? Colors.grey;
//   }

//   // ✅ دوال مساعدة
//   bool get isAssignedToDriver => status == 'assigned_to_driver';
//   bool get isReadyForDelivery => status == 'ready_for_delivery';
//   bool get isInTransit => status == 'in_transit';
//   bool get isCompleted => status == 'completed' || status == 'delivered';
//   bool get isActive => !isCompleted && status != 'cancelled';

//   double get totalPrice => pricing.finalPrice > 0 ? pricing.finalPrice : pricing.estimatedPrice;

//   String get displayFuelInfo {
//     if (fuelDetails != null) {
//       return '${fuelDetails!.fuelLiters?.toStringAsFixed(0) ?? '0'} لتر ${fuelDetails!.fuelTypeName ?? 'وقود'}';
//     }
//     return 'طلب خدمة';
//   }

//   bool get hasDriver => driverId != null && driverId!.isNotEmpty;

//   // ✅ دالة لتحديث حالة الطلب فقط
//   OrderModel withStatus(String newStatus) {
//     return copyWith(status: newStatus);
//   }

//   // ✅ دالة لتحديث السائق فقط
//   OrderModel withDriver(String driverId) {
//     return copyWith(
//       driverId: driverId,
//       status: 'assigned_to_driver',
//       assignedToDriverAt: DateTime.now(),
//     );
//   }

//   // ✅ دالة لتحديث وقت التسليم
//   OrderModel markAsDelivered() {
//     return copyWith(
//       status: 'delivered',
//       deliveredAt: DateTime.now(),
//     );
//   }

//   // ✅ دالة لتعيين وقت الاستلام
//   OrderModel markAsPickedUp() {
//     return copyWith(
//       status: 'picked_up',
//       pickedUpAt: DateTime.now(),
//     );
//   }

//   // ✅ دالة للتراجع عن التعيين
//   OrderModel unassignDriver() {
//     return copyWith(
//       driverId: null,
//       status: 'ready_for_delivery',
//       assignedToDriverAt: null,
//     );
//   }
// }

// // ================= FuelDetails =================
// class FuelDetails {
//   final double? fuelLiters;
//   final String? fuelTypeName;
//   final String? fuelTypeId;
//   final double? pricePerLiter;
//   final double? totalFuelPrice;

//   FuelDetails({
//     this.fuelLiters,
//     this.fuelTypeName,
//     this.fuelTypeId,
//     this.pricePerLiter,
//     this.totalFuelPrice,
//   });

//   factory FuelDetails.fromJson(Map<String, dynamic> json) {
//     return FuelDetails(
//       fuelLiters: (json['fuelLiters'] ?? json['liters'])?.toDouble(),
//       fuelTypeName: json['fuelTypeName'] ?? json['fuelType'],
//       fuelTypeId: json['fuelTypeId'] ?? json['fuelType'],
//       pricePerLiter: json['pricePerLiter']?.toDouble(),
//       totalFuelPrice: json['totalFuelPrice']?.toDouble(),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'fuelLiters': fuelLiters,
//       'fuelTypeName': fuelTypeName,
//       'fuelTypeId': fuelTypeId,
//       'pricePerLiter': pricePerLiter,
//       'totalFuelPrice': totalFuelPrice,
//     };
//   }

//   // ✅ دالة copyWith لـ FuelDetails
//   FuelDetails copyWith({
//     double? fuelLiters,
//     String? fuelTypeName,
//     String? fuelTypeId,
//     double? pricePerLiter,
//     double? totalFuelPrice,
//   }) {
//     return FuelDetails(
//       fuelLiters: fuelLiters ?? this.fuelLiters,
//       fuelTypeName: fuelTypeName ?? this.fuelTypeName,
//       fuelTypeId: fuelTypeId ?? this.fuelTypeId,
//       pricePerLiter: pricePerLiter ?? this.pricePerLiter,
//       totalFuelPrice: totalFuelPrice ?? this.totalFuelPrice,
//     );
//   }

//   String get displayText =>
//       '${fuelLiters?.toStringAsFixed(0) ?? '0'} لتر ${fuelTypeName ?? 'وقود'}';
// }

// // ================= OrderPricing =================
// class OrderPricing {
//   final double estimatedPrice;
//   final double finalPrice;
//   final bool priceVisible;

//   OrderPricing({
//     required this.estimatedPrice,
//     required this.finalPrice,
//     required this.priceVisible,
//   });

//   factory OrderPricing.fromJson(Map<String, dynamic> json) {
//     return OrderPricing(
//       estimatedPrice: (json['estimatedPrice'] ?? 0).toDouble(),
//       finalPrice: (json['finalPrice'] ?? 0).toDouble(),
//       priceVisible: json['priceVisible'] ?? false,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'estimatedPrice': estimatedPrice,
//       'finalPrice': finalPrice,
//       'priceVisible': priceVisible,
//     };
//   }

//   // ✅ دالة copyWith لـ OrderPricing
//   OrderPricing copyWith({
//     double? estimatedPrice,
//     double? finalPrice,
//     bool? priceVisible,
//   }) {
//     return OrderPricing(
//       estimatedPrice: estimatedPrice ?? this.estimatedPrice,
//       finalPrice: finalPrice ?? this.finalPrice,
//       priceVisible: priceVisible ?? this.priceVisible,
//     );
//   }
// }

// // ================= OrderPayment =================
// class OrderPayment {
//   final String status;
//   final PaymentProof? proof;

//   OrderPayment({
//     required this.status,
//     this.proof,
//   });

//   factory OrderPayment.fromJson(Map<String, dynamic> json) {
//     return OrderPayment(
//       status: json['status'] ?? 'pending',
//       proof: json['proof'] != null ? PaymentProof.fromJson(json['proof']) : null,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'status': status,
//       'proof': proof?.toJson(),
//     };
//   }

//   // ✅ دالة copyWith لـ OrderPayment
//   OrderPayment copyWith({
//     String? status,
//     PaymentProof? proof,
//   }) {
//     return OrderPayment(
//       status: status ?? this.status,
//       proof: proof ?? this.proof,
//     );
//   }
// }

// // ================= PaymentProof =================
// class PaymentProof {
//   final String image;
//   final String bankName;
//   final DateTime? transferDate;
//   final double amount;

//   PaymentProof({
//     required this.image,
//     required this.bankName,
//     this.transferDate,
//     required this.amount,
//   });

//   factory PaymentProof.fromJson(Map<String, dynamic> json) {
//     return PaymentProof(
//       image: json['image'] ?? '',
//       bankName: json['bankName'] ?? '',
//       transferDate: json['transferDate'] != null ? DateTime.parse(json['transferDate']) : null,
//       amount: (json['amount'] ?? 0).toDouble(),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'image': image,
//       'bankName': bankName,
//       'transferDate': transferDate?.toIso8601String(),
//       'amount': amount,
//     };
//   }

//   // ✅ دالة copyWith لـ PaymentProof
//   PaymentProof copyWith({
//     String? image,
//     String? bankName,
//     DateTime? transferDate,
//     double? amount,
//   }) {
//     return PaymentProof(
//       image: image ?? this.image,
//       bankName: bankName ?? this.bankName,
//       transferDate: transferDate ?? this.transferDate,
//       amount: amount ?? this.amount,
//     );
//   }
// }

// // ================= OrderTracking =================
// class OrderTracking {
//   final String status;
//   final LocationModel? location;
//   final DateTime timestamp;
//   final String? note;

//   OrderTracking({
//     required this.status,
//     this.location,
//     required this.timestamp,
//     this.note,
//   });

//   factory OrderTracking.fromJson(Map<String, dynamic> json) {
//     return OrderTracking(
//       status: json['status'] ?? 'pending',
//       location: json['location'] != null ? LocationModel.fromJson(json['location']) : null,
//       timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
//       note: json['note'],
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'status': status,
//       'location': location?.toJson(),
//       'timestamp': timestamp.toIso8601String(),
//       'note': note,
//     };
//   }

//   // ✅ دالة copyWith لـ OrderTracking
//   OrderTracking copyWith({
//     String? status,
//     LocationModel? location,
//     DateTime? timestamp,
//     String? note,
//   }) {
//     return OrderTracking(
//       status: status ?? this.status,
//       location: location ?? this.location,
//       timestamp: timestamp ?? this.timestamp,
//       note: note ?? this.note,
//     );
//   }
// }

// // ✅ دوال مساعدة إضافية للـ OrderModel
// extension OrderModelExtensions on OrderModel {
//   // ✅ الحصول على معلومات الطلب بشكل مبسط
//   Map<String, dynamic> toSimpleMap() {
//     return {
//       'id': id,
//       'orderNumber': orderNumber,
//       'serviceType': serviceType,
//       'status': status,
//       'statusText': statusText,
//       'totalPrice': totalPrice,
//       'fuelInfo': displayFuelInfo,
//       'hasDriver': hasDriver,
//       'driverId': driverId,
//       'createdAt': createdAt.toIso8601String(),
//     };
//   }

//   // ✅ التحقق من صحة بيانات الطلب
//   List<String> validateOrder() {
//     final errors = <String>[];
    
//     if (orderNumber.isEmpty) errors.add('رقم الطلب مطلوب');
//     if (customerId.isEmpty) errors.add('معرف العميل مطلوب');
//     if (serviceType.isEmpty) errors.add('نوع الخدمة مطلوب');
//     if (status.isEmpty) errors.add('حالة الطلب مطلوبة');
//     if (totalPrice <= 0) errors.add('السعر يجب أن يكون أكبر من الصفر');
    
//     return errors;
//   }

//   // ✅ حساب الوقت المنقضي
//   Duration get elapsedTime => DateTime.now().difference(createdAt);

//   String get elapsedTimeText {
//     final duration = elapsedTime;
//     if (duration.inDays > 0) {
//       return 'منذ ${duration.inDays} يوم';
//     } else if (duration.inHours > 0) {
//       return 'منذ ${duration.inHours} ساعة';
//     } else if (duration.inMinutes > 0) {
//       return 'منذ ${duration.inMinutes} دقيقة';
//     }
//     return 'الآن';
//   }

//   // ✅ التحقق من إمكانية التعيين للسائق
//   bool get canBeAssigned => status == 'ready_for_delivery' || status == 'pending';

//   // ✅ التحقق من إمكانية الاستلام
//   bool get canBePickedUp => status == 'assigned_to_driver' && hasDriver;

//   // ✅ التحقق من إمكانية التسليم
//   bool get canBeDelivered => status == 'picked_up' || status == 'in_transit';
// }

// // ✅ دوال مساعدة للتحويل بين النماذج
// class OrderModelConverter {
//   // ✅ تحويل من Map إلى OrderModel مع معالجة الأخطاء
//   static OrderModel? fromMap(Map<String, dynamic>? data) {
//     if (data == null) return null;
//     try {
//       return OrderModel.fromJson(data);
//     } catch (e) {
//       print('❌ Error converting map to OrderModel: $e');
//       return null;
//     }
//   }

//   // ✅ تحويل OrderModel إلى Map للتخزين
//   static Map<String, dynamic>? toMap(OrderModel? order) {
//     if (order == null) return null;
//     try {
//       return order.toJson();
//     } catch (e) {
//       print('❌ Error converting OrderModel to map: $e');
//       return null;
//     }
//   }

//   // ✅ إنشاء نموذج افتراضي للطلب
//   static OrderModel createDefault() {
//     return OrderModel(
//       id: '',
//       orderNumber: '#0000',
//       customerId: '',
//       serviceType: 'fuel',
//       description: 'طلب جديد',
//      pickupLocation: LocationModel(
//       lat: 0.0,
//       lng: 0.0,
//       address: 'موقع الاستلام',
//     ),
//     deliveryLocation: LocationModel(
//       lat: 0.0,
//       lng: 0.0,
//       address: 'موقع التسليم',
//     ),
//       pricing: OrderPricing(
//         estimatedPrice: 0.0,
//         finalPrice: 0.0,
//         priceVisible: false,
//       ),
//       payment: OrderPayment(
//         status: 'pending',
//       ),
//       status: 'pending',
//       createdAt: DateTime.now(),
//       tracking: [],
//     );
//   }

//   // ✅ دالة لتحسين قراءة OrderModel للطباعة
//   static String formatOrderInfo(OrderModel order) {
//     return '''
// 📋 معلومات الطلب:
// ├─ الرقم: ${order.orderNumber}
// ├─ النوع: ${order.serviceType == 'fuel' ? 'وقود' : 'خدمة'}
// ├─ الحالة: ${order.statusText}
// ├─ السعر: ${order.totalPrice} ر.س
// ├─ الوقود: ${order.displayFuelInfo}
// ├─ السائق: ${order.hasDriver ? '✅ معين' : '❌ غير معين'}
// └─ الوقت: ${order.elapsedTimeText}
//     ''';
//   }
// }