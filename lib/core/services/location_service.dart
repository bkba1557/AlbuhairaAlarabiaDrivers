// lib/core/services/location_service.dart

import 'package:delivery_app/data/models/location_model.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  bool _isLocationServiceEnabled = false;
  LocationPermission? _currentPermission;
  
  Future<void> initialize() async {
    _isLocationServiceEnabled = await Geolocator.isLocationServiceEnabled();
    _currentPermission = await Geolocator.checkPermission();
  }

  // ✅ إضافة دالة لتهيئة خدمات الموقع بشكل كامل
  static Future<bool> initializeLocationServices() async {
    try {
      print('📍 بدء تهيئة خدمات الموقع...');

      // 1. التحقق من أذونات الموقع
      final hasPermissions = await _checkLocationPermissions();
      
      if (!hasPermissions) {
        print('🔄 طلب أذونات الموقع...');
        final permissionGranted = await _requestLocationPermissions();
        
        if (!permissionGranted) {
          print('❌ فشل في الحصول على أذونات الموقع');
          return false;
        }
      }

      // 2. التحقق من خدمة الموقع
      final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
      
      if (!isServiceEnabled) {
        print('⚠️ خدمة الموقع غير مفعلة');
        return false;
      }

      // 3. اختبار الحصول على الموقع
      final position = await _getCurrentPosition();
      
      if (position != null) {
        print('✅ تم تهيئة خدمات الموقع بنجاح');
        print('📍 الموقع الحالي: ${position.latitude}, ${position.longitude}');
        return true;
      } else {
        print('❌ فشل في الحصول على الموقع');
        return false;
      }
    } catch (e) {
      print('❌ خطأ في تهيئة خدمات الموقع: $e');
      return false;
    }
  }


   Future<bool> isLocationEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (e) {
      print('❌ خطأ في التحقق من تفعيل الموقع: $e');
      return false;
    }
  }


  // ✅ التحقق من أذونات الموقع
  static Future<bool> _checkLocationPermissions() async {
    try {
      final status = await Permission.locationWhenInUse.status;
      return status.isGranted;
    } catch (e) {
      print('❌ خطأ في التحقق من أذونات الموقع: $e');
      return false;
    }
  }

  // ✅ طلب أذونات الموقع
  static Future<bool> _requestLocationPermissions() async {
    try {
      print('📍 طلب أذونات الموقع...');
      
      final status = await Permission.locationWhenInUse.request();
      
      if (status.isGranted) {
        print('✅ تم منح أذونات الموقع');
        return true;
      } else if (status.isDenied) {
        print('❌ تم رفض أذونات الموقع');
        return false;
      } else if (status.isPermanentlyDenied) {
        print('❌ تم رفض أذونات الموقع بشكل دائم');
        // await openAppSettings();
        return false;
      }
      
      return false;
    } catch (e) {
      print('❌ خطأ في طلب أذونات الموقع: $e');
      return false;
    }
  }

  // ✅ الحصول على الموقع الحالي
  static Future<Position?> _getCurrentPosition() async {
    try {
      final hasPermission = await _checkLocationPermissions();
      if (!hasPermission) {
        print('❌ لا توجد أذونات موقع');
        return null;
      }

      final isEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isEnabled) {
        print('❌ خدمة الموقع غير مفعلة');
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print('❌ خطأ في الحصول على الموقع: $e');
      return null;
    }
  }

  Future<LocationPermissionStatus> checkPermission() async {
    _isLocationServiceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!_isLocationServiceEnabled) {
      return LocationPermissionStatus.serviceDisabled;
    }

    _currentPermission = await Geolocator.checkPermission();
    
    switch (_currentPermission) {
      case LocationPermission.denied:
        _currentPermission = await Geolocator.requestPermission();
        return _currentPermission == LocationPermission.denied
            ? LocationPermissionStatus.denied
            : LocationPermissionStatus.granted;
      
      case LocationPermission.deniedForever:
        return LocationPermissionStatus.deniedForever;
      
      case LocationPermission.whileInUse:
      case LocationPermission.always:
        return LocationPermissionStatus.granted;
      
      case LocationPermission.unableToDetermine:
      default:
        return LocationPermissionStatus.unknown;
    }
  }


  Future<bool> requestPermission() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      
      if (permission == LocationPermission.deniedForever) {
        return false; // المستخدم رفض الموقع للأبد
      }

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      return permission == LocationPermission.whileInUse ||
             permission == LocationPermission.always;
    } catch (e) {
      print('❌ خطأ في طلب إذن الموقع: $e');
      return false;
    }
  }
  

  Future<LocationModel> getCurrentLocation() async {
    try {
      final permissionStatus = await checkPermission();
      
      if (permissionStatus != LocationPermissionStatus.granted) {
        throw LocationException(
          'الإذن الموقع مرفوض. يرجى تفعيل الإذن من إعدادات التطبيق',
          permissionStatus,
        );
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      return LocationModel(
        lat: position.latitude,
        lng: position.longitude,
        address: await _getAddressFromLatLng(position.latitude, position.longitude),
        lastUpdated: DateTime.now(),
        coordinates: {
          'lat': position.latitude,
          'lng': position.longitude,
        },
      );
    } on LocationServiceDisabledException {
      throw LocationException(
        'خدمة الموقع معطلة. يرجى تفعيل خدمة الموقع',
        LocationPermissionStatus.serviceDisabled,
      );
    } catch (e) {
      if (e is LocationException) rethrow;
      throw LocationException(
        'فشل في الحصول على الموقع: $e',
        LocationPermissionStatus.unknown,
      );
    }
  }

  

  Stream<LocationModel> get locationStream {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
        timeLimit: Duration(seconds: 30),
      ),
    ).asyncMap((position) async {
      try {
        return LocationModel(
          lat: position.latitude,
          lng: position.longitude,
          address: await _getAddressFromLatLng(position.latitude, position.longitude),
          lastUpdated: DateTime.now(),
          coordinates: {
            'lat': position.latitude,
            'lng': position.longitude,
          },
        );
      } catch (e) {
        return LocationModel(
          lat: position.latitude,
          lng: position.longitude,
          address: 'جاري تحميل العنوان...',
          lastUpdated: DateTime.now(),
          coordinates: {
            'lat': position.latitude,
            'lng': position.longitude,
          },
        );
      }
    }).handleError((error) {
      throw LocationException(
        'خطأ في تتبع الموقع: $error',
        LocationPermissionStatus.unknown,
      );
    });
  }

  Future<String> _getAddressFromLatLng(double lat, double lng) async {
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      
      if (placemarks.isNotEmpty) {
        final Placemark placemark = placemarks.first;
        
        final addressParts = [
          placemark.street,
          placemark.subLocality,
          placemark.locality,
          placemark.administrativeArea,
          placemark.country,
        ];
        
        final validParts = addressParts.where((part) => part != null && part.isNotEmpty).toList();
        
        return validParts.isNotEmpty 
            ? validParts.join(', ')
            : '${placemark.isoCountryCode ?? 'موقع غير معروف'}';
      }
      return 'موقع غير معروف';
    } catch (e) {
      return '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
    }
  }

  Future<double> calculateDistance(
    double startLat, 
    double startLng, 
    double endLat, 
    double endLng,
  ) async {
    try {
      return await Geolocator.distanceBetween(
        startLat, startLng, endLat, endLng,
      );
    } catch (e) {
      throw Exception('فشل في حساب المسافة: $e');
    }
  }

  bool get isLocationServiceEnabled => _isLocationServiceEnabled;
  LocationPermission? get currentPermission => _currentPermission;
  
  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }
  
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  // ✅ دالة مساعدة للتحقق السريع من الموقع
  static Future<bool> quickLocationCheck() async {
    try {
      final hasPermissions = await _checkLocationPermissions();
      if (!hasPermissions) return false;

      final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isServiceEnabled) return false;

      return true;
    } catch (e) {
      print('❌ خطأ في التحقق السريع من الموقع: $e');
      return false;
    }
  }
}

enum LocationPermissionStatus {
  granted,
  denied,
  deniedForever,
  serviceDisabled,
  unknown, unavailable,
}

class LocationException implements Exception {
  final String message;
  final LocationPermissionStatus status;

  LocationException(this.message, this.status);

  @override
  String toString() => message;
  
  bool get shouldRequestPermission => 
      status == LocationPermissionStatus.denied;
  
  bool get shouldOpenSettings => 
      status == LocationPermissionStatus.deniedForever ||
      status == LocationPermissionStatus.serviceDisabled;
}