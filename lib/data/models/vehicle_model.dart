// lib/data/models/driver/vehicle_model.dart
import 'package:flutter/material.dart';

class VehicleInfo {
  final String type;
  final String model;
  final int? year;
  final String licensePlate;
  final String color;
  final VehicleInsurance insurance;

  VehicleInfo({
    required this.type,
    required this.model,
    this.year,
    required this.licensePlate,
    required this.color,
    required this.insurance,
  });

  factory VehicleInfo.fromJson(Map<String, dynamic> json) {
    return VehicleInfo(
      type: json['type'] ?? '',
      model: json['model'] ?? '',
      year: json['year'],
      licensePlate: json['licensePlate'] ?? '',
      color: json['color'] ?? '',
      insurance: VehicleInsurance.fromJson(json['insurance'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'model': model,
      'year': year,
      'licensePlate': licensePlate,
      'color': color,
      'insurance': insurance.toJson(),
    };
  }

  bool get isValid {
    return type.isNotEmpty &&
        model.isNotEmpty &&
        licensePlate.isNotEmpty &&
        color.isNotEmpty;
  }

  String get displayInfo {
    return '$type - $model - $color';
  }
}

class VehicleInsurance {
  final String file;
  final DateTime? expiryDate;
  final bool verified;

  VehicleInsurance({
    this.file = '',
    this.expiryDate,
    this.verified = false,
  });

  factory VehicleInsurance.fromJson(Map<String, dynamic> json) {
    return VehicleInsurance(
      file: json['file'] ?? '',
      expiryDate: json['expiryDate'] != null ? DateTime.parse(json['expiryDate']) : null,
      verified: json['verified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'file': file,
      'expiryDate': expiryDate?.toIso8601String(),
      'verified': verified,
    };
  }

  bool get hasFile => file.isNotEmpty;
  bool get isExpired {
    if (expiryDate == null) return false;
    return DateTime.now().isAfter(expiryDate!);
  }

  bool get isValid => hasFile && !isExpired && verified;

  String get status {
    if (!hasFile) return 'غير مرفوع';
    if (isExpired) return 'منتهي';
    if (!verified) return 'قيد المراجعة';
    return 'ساري';
  }

  Color get statusColor {
    if (!hasFile) return Colors.red;
    if (isExpired) return Colors.orange;
    if (!verified) return Colors.blue;
    return Colors.green;
  }
}