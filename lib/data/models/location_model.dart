// lib/data/models/location_model.dart

import 'dart:math';
import 'package:geolocator/geolocator.dart';

class LocationModel {
  final double lat;
  final double lng;
  final String address;
  final DateTime? lastUpdated;
  final Map<String, double> coordinates;

  LocationModel({
    required this.lat,
    required this.lng,
    required this.address,
    this.lastUpdated,
    Map<String, double>? coordinates,
  }) : coordinates = coordinates ?? {'lat': lat, 'lng': lng};

  // ✅ factory constructor للبيانات من الـ API
  factory LocationModel.fromJson(Map<String, dynamic> json) {
    double? parsedLat;
    double? parsedLng;

    // ✅ معالجة مختلف أشكال البيانات من الـ API
    if (json['coordinates'] is Map) {
      parsedLat = _parseDouble(json['coordinates']?['lat']);
      parsedLng = _parseDouble(json['coordinates']?['lng']);
    } else if (json['location'] is Map) {
      parsedLat = _parseDouble(json['location']?['lat']);
      parsedLng = _parseDouble(json['location']?['lng']);
    } else if (json['lat'] != null && json['lng'] != null) {
      parsedLat = _parseDouble(json['lat']);
      parsedLng = _parseDouble(json['lng']);
    }

    // ✅ القيم الافتراضية إذا فشل التحليل
    parsedLat ??= 0.0;
    parsedLng ??= 0.0;

    // ✅ معالجة العنوان
    String address = '';
    if (json['address'] is String) {
      address = json['address'];
    } else if (json['formattedAddress'] is String) {
      address = json['formattedAddress'];
    } else if (json['locationAddress'] is String) {
      address = json['locationAddress'];
    }

    // ✅ معالجة التاريخ
    DateTime? lastUpdated;
    try {
      if (json['lastUpdated'] != null) {
        lastUpdated = DateTime.parse(json['lastUpdated'].toString());
      } else if (json['updatedAt'] != null) {
        lastUpdated = DateTime.parse(json['updatedAt'].toString());
      }
    } catch (e) {
      lastUpdated = null;
    }

    return LocationModel(
      lat: parsedLat,
      lng: parsedLng,
      address: address,
      lastUpdated: lastUpdated,
      coordinates: {
        'lat': parsedLat,
        'lng': parsedLng,
      },
    );
  }

  // ✅ دالة مساعدة لتحويل الأرقام
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value.replaceAll(RegExp(r'[^\d.]'), ''));
    }
    return null;
  }

  // ✅ Convert to JSON للتخزين المحلي أو إرسال للـ API
  Map<String, dynamic> toJson() {
    return {
      'coordinates': {
        'lat': lat,
        'lng': lng,
      },
      'address': address,
      'lastUpdated': lastUpdated?.toIso8601String(),
      'lat': lat,
      'lng': lng,
    };
  }

  // ✅ Convert to JSON لإرسال تحديثات الموقع للـ API
  Map<String, dynamic> toLocationUpdateJson() {
    return {
      'location': {
        'coordinates': {
          'lat': lat,
          'lng': lng,
        },
        'address': address,
        'lastUpdated': DateTime.now().toIso8601String(),
      }
    };
  }

  // ✅ دوال مساعدة
  bool get isValid => lat != 0.0 && lng != 0.0;
  
  bool get hasAddress => address.isNotEmpty && address != 'موقع غير معروف';
  
  String get coordinatesString => '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';

  // ✅ copyWith لإنشاء نسخة معدلة - محسنة للتكامل
  LocationModel copyWith({
    double? lat,
    double? lng,
    String? address,
    DateTime? lastUpdated,
    Map<String, double>? coordinates,
  }) {
    return LocationModel(
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      address: address ?? this.address,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      coordinates: coordinates ?? this.coordinates,
    );
  }

  // ✅ equals للمقارنة
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is LocationModel &&
        other.lat == lat &&
        other.lng == lng &&
        other.address == address;
  }

  @override
  int get hashCode => Object.hash(lat, lng, address);

  // ✅ toString لل debugging
  @override
  String toString() {
    return 'LocationModel(lat: $lat, lng: $lng, address: $address, lastUpdated: $lastUpdated)';
  }

  // ✅ دالة لحساب المسافة بين موقعين - مصححة
  double distanceTo(LocationModel other) {
    const earthRadius = 6371.0; // نصف قطر الأرض بالكيلومتر
    
    final dLat = _degreesToRadians(other.lat - lat);
    final dLng = _degreesToRadians(other.lng - lng);
    
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat)) *
            cos(_degreesToRadians(other.lat)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadius * c; // المسافة بالكيلومتر
  }

  double _degreesToRadians(double degrees) {
    return degrees * (pi / 180.0);
  }

  // ✅ دالة للتحقق إذا كان الموقع ضمن نطاق معين
  bool isWithinRadius(LocationModel center, double radiusKm) {
    return distanceTo(center) <= radiusKm;
  }

  // ✅ دالة إضافية: الحصول على المسافة بصيغة مقروءة
  String getFormattedDistanceTo(LocationModel other) {
    final distanceKm = distanceTo(other);
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).round()} متر';
    } else {
      return '${distanceKm.toStringAsFixed(1)} كم';
    }
  }

  // ✅ دالة لإنشاء موقع افتراضي
  static LocationModel createDefault({String address = 'موقع غير معروف'}) {
    return LocationModel(
      lat: 0.0,
      lng: 0.0,
      address: address,
      lastUpdated: DateTime.now(),
    );
  }

  // ✅ دالة لتحديث العنوان فقط
  LocationModel withAddress(String newAddress) {
    return copyWith(
      address: newAddress,
      lastUpdated: DateTime.now(),
    );
  }

  // ✅ دالة لتحديث الإحداثيات فقط
  LocationModel withCoordinates(double newLat, double newLng) {
    return copyWith(
      lat: newLat,
      lng: newLng,
      lastUpdated: DateTime.now(),
      coordinates: {'lat': newLat, 'lng': newLng},
    );
  }

  // ✅ دالة للتحقق من القرب
  bool isNearby(LocationModel other, {double thresholdKm = 0.5}) {
    return distanceTo(other) <= thresholdKm;
  }

  // ✅ دالة للحصول على الاتجاه
  String getDirectionTo(LocationModel other) {
    final dLng = other.lng - lng;
    final dLat = other.lat - lat;
    
    if (dLat.abs() > dLng.abs()) {
      return dLat > 0 ? 'شمال' : 'جنوب';
    } else {
      return dLng > 0 ? 'شرق' : 'غرب';
    }
  }
}

// ✅ extension لتحويل Position إلى LocationModel
extension PositionToLocation on Position {
  LocationModel toLocationModel({String? customAddress}) {
    return LocationModel(
      lat: latitude,
      lng: longitude,
      address: customAddress ?? 'جاري تحميل العنوان...',
      lastUpdated: timestamp,
      coordinates: {
        'lat': latitude,
        'lng': longitude,
      },
    );
  }
}

// ✅ extension لتحويل Map إلى LocationModel
extension MapToLocation on Map<String, dynamic> {
  LocationModel toLocationModel() {
    return LocationModel.fromJson(this);
  }
}

// ✅ دوال مساعدة للتعامل مع LocationModel
class LocationHelper {
  // ✅ حساب المركز المتوسط لعدة مواقع
  static LocationModel calculateCentroid(List<LocationModel> locations) {
    if (locations.isEmpty) {
      return LocationModel.createDefault();
    }
    
    double sumLat = 0;
    double sumLng = 0;
    
    for (var location in locations) {
      sumLat += location.lat;
      sumLng += location.lng;
    }
    
    final avgLat = sumLat / locations.length;
    final avgLng = sumLng / locations.length;
    
    return LocationModel(
      lat: avgLat,
      lng: avgLng,
      address: 'مركز المنطقة',
      lastUpdated: DateTime.now(),
    );
  }

  // ✅ ترتيب المواقع حسب القرب من موقع مركزي
  static List<LocationModel> sortByDistance(
    LocationModel center,
    List<LocationModel> locations,
  ) {
    locations.sort((a, b) {
      final distanceA = center.distanceTo(a);
      final distanceB = center.distanceTo(b);
      return distanceA.compareTo(distanceB);
    });
    
    return locations;
  }

  // ✅ التحقق من صحة مجموعة مواقع
  static List<LocationModel> validateLocations(List<LocationModel> locations) {
    return locations.where((location) => location.isValid).toList();
  }

  // ✅ تحويل قائمة مواقع إلى قائمة إحداثيات
  static List<Map<String, double>> toCoordinatesList(List<LocationModel> locations) {
    return locations.map((location) => location.coordinates).toList();
  }

  // ✅ إنشاء منطقة محيطة (bounding box)
  static Map<String, LocationModel> createBoundingBox(List<LocationModel> locations) {
    if (locations.isEmpty) {
      return {
        'northeast': LocationModel.createDefault(),
        'southwest': LocationModel.createDefault(),
      };
    }
    
    double minLat = locations.first.lat;
    double maxLat = locations.first.lat;
    double minLng = locations.first.lng;
    double maxLng = locations.first.lng;
    
    for (var location in locations) {
      minLat = min(minLat, location.lat);
      maxLat = max(maxLat, location.lat);
      minLng = min(minLng, location.lng);
      maxLng = max(maxLng, location.lng);
    }
    
    return {
      'northeast': LocationModel(
        lat: maxLat,
        lng: maxLng,
        address: 'الركن الشمالي الشرقي',
        lastUpdated: DateTime.now(),
      ),
      'southwest': LocationModel(
        lat: minLat,
        lng: minLng,
        address: 'الركن الجنوبي الغربي',
        lastUpdated: DateTime.now(),
      ),
    };
  }

  // ✅ حساب المسافة الإجمالية لمسار
  static double calculatePathDistance(List<LocationModel> path) {
    if (path.length < 2) return 0.0;
    
    double totalDistance = 0.0;
    for (int i = 0; i < path.length - 1; i++) {
      totalDistance += path[i].distanceTo(path[i + 1]);
    }
    
    return totalDistance;
  }
}

// ✅ دوال مساعدة للتعامل مع المسافات والاتجاهات
extension LocationUtils on LocationModel {
  // ✅ الحصول على معلومات الموقع بشكل مبسط
  Map<String, dynamic> toSimpleMap() {
    return {
      'lat': lat,
      'lng': lng,
      'address': address,
      'isValid': isValid,
      'hasAddress': hasAddress,
      'coordinatesString': coordinatesString,
    };
  }

  // ✅ تحويل إلى وصف نصي
  String toDescription() {
    if (!isValid) return 'موقع غير صالح';
    if (!hasAddress) return coordinatesString;
    return '$address ($coordinatesString)';
  }

  // ✅ التحقق من التماثل
  bool isSameAs(LocationModel? other) {
    if (other == null) return false;
    return lat == other.lat && lng == other.lng;
  }

  // ✅ تحديث التاريخ فقط
  LocationModel updateTimestamp() {
    return copyWith(lastUpdated: DateTime.now());
  }

  // ✅ الحصول على الاتجاه الأساسي
  String get cardinalDirection {
    if (lng >= -15 && lng <= 45 && lat >= 12 && lat <= 37) {
      return 'الشرق الأوسط';
    } else if (lat > 0) {
      return 'النصف الشمالي';
    } else {
      return 'النصف الجنوبي';
    }
  }
}