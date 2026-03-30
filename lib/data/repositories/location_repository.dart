// lib/data/repositories/location_repository.dart

import 'dart:convert';
import 'dart:math';
import 'package:delivery_app/core/constants/app_constants.dart';
import 'package:delivery_app/data/models/location_model.dart';
import 'package:http/http.dart' as http;


class LocationRepository {
  final String baseUrl = ApiEndpoints.baseUrl;

  // ✅ تحديث موقع السائق
  Future<Map<String, dynamic>> updateDriverLocation(LocationModel location) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl${ApiEndpoints.updateDriverLocation}'),
        headers: {
          'Content-Type': 'application/json',
          // سيتم إضافة التوكن في الـ Interceptor
        },
        body: jsonEncode({
          'location': {
            'coordinates': {
              'lat': location.lat,
              'lng': location.lng,
            },
            'address': location.address,
            'lastUpdated': location.lastUpdated?.toIso8601String(),
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'] ?? 'تم تحديث الموقع',
          'data': data,
        };
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'فشل في تحديث الموقع: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('خطأ في تحديث الموقع: $e');
    }
  }

  // ✅ الحصول على اتجاهات القيادة
  Future<Map<String, dynamic>> getDrivingDirections({
    required LocationModel start,
    required LocationModel end,
  }) async {
    try {
      // في التطبيق الحقيقي، سيتم استخدام Google Maps API
      // هذا تنفيذ مبسط
      final distance = _calculateDistance(
        start.lat,
        start.lng,
        end.lat,
        end.lng,
      );

      final duration = distance * 2; // تقدير وقت الوصول (دقائق)

      return {
        'success': true,
        'distance': distance, // بالكيلومتر
        'duration': duration, // بالدقائق
        'polyline': '', // سيتم إضافة polyline حقيقي
        'routes': [
          {
            'start': start.toJson(),
            'end': end.toJson(),
            'distance': distance,
            'duration': duration,
          }
        ],
      };
    } catch (e) {
      throw Exception('خطأ في حساب الاتجاهات: $e');
    }
  }

  // ✅ البحث عن عنوان
  Future<List<LocationModel>> searchAddress(String query) async {
    try {
      // في التطبيق الحقيقي، سيتم استخدام خدمة Geocoding
      // هذا تنفيذ مبسط
      if (query.isEmpty) {
        return [];
      }

      await Future.delayed(const Duration(milliseconds: 500));

      // نتائج وهمية للاختبار
      return [
        LocationModel(
          lat: 24.7136,
          lng: 46.6753,
          address: 'الرياض، المملكة العربية السعودية',
          lastUpdated: DateTime.now(),
        ),
        LocationModel(
          lat: 24.7743,
          lng: 46.7386,
          address: 'حي النخيل، الرياض',
          lastUpdated: DateTime.now(),
        ),
        LocationModel(
          lat: 24.7612,
          lng: 46.6823,
          address: 'حي العليا، الرياض',
          lastUpdated: DateTime.now(),
        ),
      ];
    } catch (e) {
      throw Exception('خطأ في البحث: $e');
    }
  }

  // ✅ الحصول على الموقع الحالي
  Future<LocationModel> getCurrentLocation() async {
    try {
      // في التطبيق الحقيقي، سيتم استخدام geolocator package
      // هذا تنفيذ مبسط
      await Future.delayed(const Duration(seconds: 1));

      return LocationModel(
        lat: 24.7136,
        lng: 46.6753,
        address: 'الرياض، المملكة العربية السعودية',
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      throw Exception('خطأ في الحصول على الموقع: $e');
    }
  }

  // ✅ تحويل الإحداثيات إلى عنوان
  Future<String> reverseGeocode(double lat, double lng) async {
    try {
      // في التطبيق الحقيقي، سيتم استخدام Reverse Geocoding
      await Future.delayed(const Duration(milliseconds: 300));

      // محاكاة لعناوين بناءً على الإحداثيات
      if (lat >= 24.7 && lat <= 24.8 && lng >= 46.6 && lng <= 46.7) {
        return 'الرياض، المملكة العربية السعودية';
      } else if (lat >= 21.4 && lat <= 21.5 && lng >= 39.8 && lng <= 39.9) {
        return 'مكة المكرمة، المملكة العربية السعودية';
      } else {
        return 'عنوان تقريبي (${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)})';
      }
    } catch (e) {
      throw Exception('خطأ في تحويل الإحداثيات: $e');
    }
  }

  // ✅ حساب المسافة بين نقطتين (Haversine formula)
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371; // نصف قطر الأرض بالكيلومتر

    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    final distance = earthRadius * c;

    return double.parse(distance.toStringAsFixed(2)); // تقريب لرقمين عشريين
  }

  double _toRadians(double degree) {
    return degree * pi / 180;
  }

  // ✅ دالة إضافية: التحقق من صحة الإحداثيات
  bool isValidCoordinates(double lat, double lng) {
    return lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180;
  }

  // ✅ دالة إضافية: حساب المسافة بين موقعين باستخدام LocationModel
  double calculateDistanceBetween(LocationModel loc1, LocationModel loc2) {
    return _calculateDistance(loc1.lat, loc1.lng, loc2.lat, loc2.lng);
  }

  // ✅ دالة إضافية: الحصول على مواقع قريبة
  Future<List<LocationModel>> getNearbyLocations(LocationModel center, double radiusKm) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));

      // محاكاة لمواقع قريبة
      final nearbyLocations = [
        LocationModel(
          lat: center.lat + 0.01,
          lng: center.lng + 0.01,
          address: 'موقع قريب 1',
          lastUpdated: DateTime.now(),
        ),
        LocationModel(
          lat: center.lat - 0.005,
          lng: center.lng + 0.008,
          address: 'موقع قريب 2',
          lastUpdated: DateTime.now(),
        ),
        LocationModel(
          lat: center.lat + 0.008,
          lng: center.lng - 0.005,
          address: 'موقع قريب 3',
          lastUpdated: DateTime.now(),
        ),
      ];

      // تصفية المواقع ضمن النطاق المطلوب
      return nearbyLocations.where((location) {
        final distance = _calculateDistance(
          center.lat, center.lng, location.lat, location.lng
        );
        return distance <= radiusKm;
      }).toList();
    } catch (e) {
      throw Exception('خطأ في الحصول على المواقع القريبة: $e');
    }
  }
}