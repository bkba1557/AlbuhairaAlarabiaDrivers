// 🎯 موديل تعيين الطلبات للسائق
class DriverAssignment {
  final String orderId;
  final String orderNumber;
  final String driverId;
  final String driverName;
  final DateTime assignedAt;
  final String assignedBy;
  final String? notes;

  DriverAssignment({
    required this.orderId,
    required this.orderNumber,
    required this.driverId,
    required this.driverName,
    required this.assignedAt,
    required this.assignedBy,
    this.notes,
  });

  factory DriverAssignment.fromJson(Map<String, dynamic> json) {
    return DriverAssignment(
      orderId: json['orderId']?.toString() ?? '',
      orderNumber: json['orderNumber']?.toString() ?? '',
      driverId: json['driverId']?.toString() ?? '',
      driverName: json['driverName']?.toString() ?? '',
      assignedAt: DateTime.parse(json['assignedAt']?.toString() ?? DateTime.now().toIso8601String()),
      assignedBy: json['assignedBy']?.toString() ?? '',
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'orderNumber': orderNumber,
      'driverId': driverId,
      'driverName': driverName,
      'assignedAt': assignedAt.toIso8601String(),
      'assignedBy': assignedBy,
      'notes': notes,
    };
  }

  // ✅ معلومات التعيين
  String get assignmentInfo {
    return 'تم تعيين الطلب #$orderNumber للسائق $driverName';
  }
}