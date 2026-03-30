import 'dart:async';
import 'dart:math';
import 'package:delivery_app/core/services/location_service.dart';
import 'package:delivery_app/data/models/location_model.dart';
import 'package:delivery_app/data/repositories/driver_repository.dart';
import 'package:flutter/material.dart';

class LocationProvider with ChangeNotifier {
  // البيانات
  LocationModel? _currentLocation;
  bool _isTracking = false;
  bool _isUpdatingLocation = false;
  bool _hasPermission = false;
  bool _locationServicesEnabled = false;
  String? _error;
  LocationPermissionStatus? _permissionStatus;

  // إحصائيات التتبع
  DateTime? _trackingStartTime;
  double _totalDistanceTracked = 0.0;
  LocationModel? _lastTrackedLocation;

  // Getters
  LocationModel? get currentLocation => _currentLocation;
  bool get isTracking => _isTracking;
  bool get isUpdatingLocation => _isUpdatingLocation;
  bool get hasPermission => _hasPermission;
  bool get locationServicesEnabled => _locationServicesEnabled;
  String? get error => _error;
  LocationPermissionStatus? get permissionStatus => _permissionStatus;
  double get totalDistanceTracked => _totalDistanceTracked;
  bool get hasCurrentLocation => _currentLocation != null;
  bool get canTrackLocation => _hasPermission && _locationServicesEnabled;

  // الخدمات
  final LocationService _locationService;
  final DriverRepository? _driverRepository;

  StreamSubscription<LocationModel>? _locationSubscription;
  Timer? _updateLocationTimer;

  // Constructor
  LocationProvider({
    required LocationService locationService,
    DriverRepository? driverRepository,
  })  : _locationService = locationService,
        _driverRepository = driverRepository;

  // ✅ تهيئة خدمات الموقع
  Future<void> initializeLocation() async {
    try {
      _isUpdatingLocation = true;
      _error = null;
      notifyListeners();

      print('📍 تهيئة خدمات الموقع...');

      // 1. التحقق من تفعيل خدمات الموقع
      _locationServicesEnabled = await _locationService.isLocationEnabled();

      if (!_locationServicesEnabled) {
        _error = 'خدمات الموقع معطلة. يرجى تفعيلها من إعدادات الجهاز';
        _isUpdatingLocation = false;
        notifyListeners();
        return;
      }

      // 2. التحقق من صلاحيات الموقع
      final status = await _locationService.checkPermission();
      _permissionStatus = status;
      _hasPermission = status == LocationPermissionStatus.granted;

      if (!_hasPermission) {
        _error = _getPermissionErrorMessage(status);
        _isUpdatingLocation = false;
        notifyListeners();
        return;
      }

      // 3. الحصول على الموقع الحالي
      await _updateCurrentLocation();

      _isUpdatingLocation = false;
      notifyListeners();
    } catch (e) {
      _error = 'فشل في تهيئة الموقع: ${e.toString()}';
      _isUpdatingLocation = false;
      print('❌ خطأ في تهيئة الموقع: $e');
      notifyListeners();
    }
  }

  // 🔐 طلب إذن الموقع
  Future<bool> requestPermission() async {
    try {
      _isUpdatingLocation = true;
      _error = null;
      notifyListeners();

      print('🔐 طلب إذن الموقع...');

      final result = await _locationService.requestPermission();
      _hasPermission = result;

      if (!_hasPermission) {
        _error = 'تم رفض إذن الموقع. يرجى منح الإذن لاستخدام التطبيق';
        _isUpdatingLocation = false;
        notifyListeners();
        return false;
      }

      // تحديث حالة الإذن
      final status = await _locationService.checkPermission();
      _permissionStatus = status;
      _hasPermission = status == LocationPermissionStatus.granted;

      // الحصول على الموقع بعد منح الإذن
      if (_hasPermission) {
        await _updateCurrentLocation();
      }

      _isUpdatingLocation = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'فشل في طلب إذن الموقع: ${e.toString()}';
      _isUpdatingLocation = false;
      print('❌ خطأ في طلب الإذن: $e');
      notifyListeners();
      return false;
    }
  }

  // ⚡ بدء تتبع الموقع المستمر
  Future<void> startLocationTracking() async {
    try {
      // التحقق من الشروط
      if (!_locationServicesEnabled) {
        _error = 'خدمات الموقع معطلة';
        notifyListeners();
        return;
      }

      if (!_hasPermission) {
        _error = 'لا يوجد إذن لتتبع الموقع';
        notifyListeners();
        return;
      }

      print('📍 بدء تتبع الموقع...');

      _isTracking = true;
      _trackingStartTime = DateTime.now();
      _totalDistanceTracked = 0.0;
      _error = null;

      // بدء الاستماع لتحديثات الموقع
      _locationSubscription = _locationService.locationStream.listen(
        _handleLocationUpdate,
        onError: (error) {
          _error = 'خطأ في تتبع الموقع: $error';
          _isTracking = false;
          print('❌ خطأ في تتبع الموقع: $error');
          notifyListeners();
        },
        cancelOnError: true,
      );

      // بدء مؤقت لتحديث الموقع للسيرفر
      _startUpdateTimer();

      notifyListeners();
      print('✅ بدأ تتبع الموقع');
    } catch (e) {
      _error = 'فشل في بدء تتبع الموقع: ${e.toString()}';
      _isTracking = false;
      print('❌ خطأ في بدء التتبع: $e');
      notifyListeners();
    }
  }

  // 🛑 إيقاف تتبع الموقع
  void stopLocationTracking() {
    print('🛑 إيقاف تتبع الموقع...');

    _isTracking = false;
    _trackingStartTime = null;

    _locationSubscription?.cancel();
    _locationSubscription = null;

    _stopUpdateTimer();

    notifyListeners();
    print('✅ تم إيقاف تتبع الموقع');
  }

  // 🔄 تحديث الموقع الحالي يدوياً
  Future<void> updateCurrentLocation() async {
    try {
      _isUpdatingLocation = true;
      _error = null;
      notifyListeners();

      if (!_hasPermission) {
        throw Exception('لا يوجد إذن للوصول للموقع');
      }

      print('🔄 تحديث الموقع الحالي...');

      await _updateCurrentLocation();

      _isUpdatingLocation = false;
      notifyListeners();

      print('✅ تم تحديث الموقع');
    } catch (e) {
      _error = 'فشل في تحديث الموقع: ${e.toString()}';
      _isUpdatingLocation = false;
      print('❌ خطأ في تحديث الموقع: $e');
      notifyListeners();
    }
  }

  // 🔄 تحديث الموقع الحالي (داخلية)
  Future<void> _updateCurrentLocation() async {
    try {
      final location = await _locationService.getCurrentLocation();
      _currentLocation = location;
      _lastTrackedLocation = location;

      // تحديث الموقع في السيرفر
      await _updateLocationOnServer(location);
    } catch (e) {
      if (e is LocationException) {
        if (e.shouldRequestPermission) {
          _error = 'يحتاج التطبيق إلى إذن الموقع';
          _permissionStatus = LocationPermissionStatus.denied;
          _hasPermission = false;
        } else if (e.shouldOpenSettings) {
          _error = 'يحتاج التطبيق إلى إذن الموقع من الإعدادات';
          _permissionStatus = LocationPermissionStatus.deniedForever;
          _hasPermission = false;
        } else {
          _error = e.message;
        }
      } else {
        _error = 'فشل في الحصول على الموقع: $e';
      }
      rethrow;
    }
  }

  // 📍 معالجة تحديث الموقع
  void _handleLocationUpdate(LocationModel location) {
    try {
      _currentLocation = location;

      // حساب المسافة المقطوعة
      if (_lastTrackedLocation != null) {
        final distance = _calculateDistance(
          _lastTrackedLocation!.lat,
          _lastTrackedLocation!.lng,
          location.lat,
          location.lng,
        );

        if (distance > 0) {
          _totalDistanceTracked += distance;
        }
      }

      _lastTrackedLocation = location;

      // تحديث العرض
      notifyListeners();
    } catch (e) {
      print('⚠️ خطأ في معالجة تحديث الموقع: $e');
    }
  }

  // ⏰ بدء مؤقت تحديث السيرفر
  void _startUpdateTimer() {
    _stopUpdateTimer(); // تأكد من إيقاف أي مؤقد سابق

    _updateLocationTimer = Timer.periodic(
      const Duration(seconds: 30), // تحديث كل 30 ثانية
      (timer) async {
        if (_currentLocation != null && _driverRepository != null) {
          try {
            await _updateLocationOnServer(_currentLocation!);
          } catch (e) {
            print('⚠️ فشل في تحديث الموقع على السيرفر: $e');
          }
        }
      },
    );
  }

  // ⏰ إيقاف مؤقت التحديث
  void _stopUpdateTimer() {
    _updateLocationTimer?.cancel();
    _updateLocationTimer = null;
  }

  Future<void> _updateLocationOnServer(LocationModel location) async {
    if (_driverRepository == null) return;
    if (!_isTracking) return; // 🔥 ده يمنع spam errors

    await _driverRepository!.updateLocation(
      lat: location.lat,
      lng: location.lng,
      address: location.address,
    );
  }

  // 📏 حساب المسافة بين نقطتين
  double _calculateDistance(
      double lat1, double lng1, double lat2, double lng2) {
    // حساب المسافة باستخدام Haversine formula
    const earthRadius = 6371000.0; // متر

    final lat1Rad = _toRadians(lat1);
    final lat2Rad = _toRadians(lat2);
    final deltaLat = _toRadians(lat2 - lat1);
    final deltaLng = _toRadians(lng2 - lng1);

    final a = sin(deltaLat / 2) * sin(deltaLat / 2) +
        cos(lat1Rad) * cos(lat2Rad) * sin(deltaLng / 2) * sin(deltaLng / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c; // المسافة بالمتر
  }

  double _toRadians(double degrees) => degrees * (pi / 180.0);

  // 📍 فتح إعدادات الموقع
  Future<void> openLocationSettings() async {
    try {
      await _locationService.openLocationSettings();
    } catch (e) {
      _error = 'فشل في فتح إعدادات الموقع: $e';
      notifyListeners();
    }
  }

  // 📍 فتح إعدادات التطبيق
  Future<void> openAppSettings() async {
    try {
      await _locationService.openAppSettings();
    } catch (e) {
      _error = 'فشل في فتح إعدادات التطبيق: $e';
      notifyListeners();
    }
  }

  // 📍 الحصول على المسافة إلى وجهة
  Future<double> calculateDistanceToDestination(
      double destLat, double destLng) async {
    if (_currentLocation == null) return 0.0;

    try {
      final distance = await _locationService.calculateDistance(
        _currentLocation!.lat,
        _currentLocation!.lng,
        destLat,
        destLng,
      );

      return distance;
    } catch (e) {
      print('❌ خطأ في حساب المسافة: $e');
      return 0.0;
    }
  }

  // 📍 الحصول على الوقت المتوقع
  Future<Duration> calculateEstimatedTime(double destLat, double destLng,
      {double averageSpeed = 30.0}) async {
    if (_currentLocation == null) return Duration.zero;

    try {
      final distance = await calculateDistanceToDestination(destLat, destLng);

      if (distance <= 0 || averageSpeed <= 0) {
        return Duration.zero;
      }

      // حساب الوقت بالثواني (المسافة بالكيلومتر / السرعة بالساعة * 3600)
      final timeInSeconds = (distance / averageSpeed) * 3600;

      return Duration(seconds: timeInSeconds.toInt());
    } catch (e) {
      print('❌ خطأ في حساب الوقت المتوقع: $e');
      return Duration.zero;
    }
  }

  // 📍 الحصول على العنوان من الإحداثيات
  Future<String?> getAddressFromCoordinates(double lat, double lng) async {
    try {
      // استخدام الدالة المساعدة في LocationService
      final address = await _getAddressFromLatLng(lat, lng);
      return address;
    } catch (e) {
      print('❌ خطأ في الحصول على العنوان: $e');
      return null;
    }
  }

  // 📍 دالة مساعدة للحصول على العنوان من الإحداثيات
  Future<String> _getAddressFromLatLng(double lat, double lng) async {
    try {
      // في LocationService الحقيقي، سيكون هناك دالة خاصة بذلك
      // هذه نسخة مبسطة
      return '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
    } catch (e) {
      print('❌ خطأ في تحويل الإحداثيات: $e');
      return 'موقع غير معروف';
    }
  }

  // ❌ مسح الخطأ
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // 🔄 إعادة تعيين الإحصائيات
  void resetTrackingStats() {
    _totalDistanceTracked = 0.0;
    _lastTrackedLocation = null;
    _trackingStartTime = null;
    notifyListeners();
  }

  // 📊 الحصول على معلومات التتبع
  Map<String, dynamic> get trackingInfo {
    return {
      'isTracking': _isTracking,
      'hasPermission': _hasPermission,
      'locationServicesEnabled': _locationServicesEnabled,
      'currentLocation': _currentLocation?.toJson(),
      'totalDistanceTracked': _totalDistanceTracked,
      'trackingStartTime': _trackingStartTime?.toIso8601String(),
      'permissionStatus': _permissionStatus?.toString(),
    };
  }

  // ❗ رسائل خطأ الإذن
  String _getPermissionErrorMessage(LocationPermissionStatus? status) {
    if (status == null) return 'حالة الإذن غير معروفة';

    switch (status) {
      case LocationPermissionStatus.denied:
        return 'تم رفض إذن الموقع. يرجى منح الإذن لاستخدام التطبيق';
      case LocationPermissionStatus.deniedForever:
        return 'تم رفض إذن الموقع بشكل دائم. يرجى تفعيله من إعدادات التطبيق';
      case LocationPermissionStatus.serviceDisabled:
        return 'خدمة الموقع معطلة. يرجى تفعيلها من إعدادات الجهاز';
      case LocationPermissionStatus.unavailable:
        return 'خدمة الموقع غير متوفرة على هذا الجهاز';
      case LocationPermissionStatus.granted:
        return 'تم منح الإذن';
      case LocationPermissionStatus.unknown:
      default:
        return 'لا يمكن الوصول إلى خدمة الموقع';
    }
  }

  // 📊 معلومات الموقع للتقرير
  Map<String, dynamic> get locationReport {
    return {
      'currentLocation': _currentLocation?.toJson(),
      'trackingStatus': {
        'isTracking': _isTracking,
        'startedAt': _trackingStartTime?.toIso8601String(),
        'totalDistanceKm': (_totalDistanceTracked / 1000).toStringAsFixed(2),
        'duration': _trackingStartTime != null
            ? DateTime.now().difference(_trackingStartTime!).toString()
            : '00:00:00',
      },
      'permissionStatus': _permissionStatus?.toString(),
      'lastUpdated': DateTime.now().toIso8601String(),
    };
  }

  // ✅ دالة مساعدة للتهيئة الكاملة
  Future<bool> initializeFullLocationService() async {
    try {
      print('📍 بدء تهيئة خدمات الموقع الكاملة...');

      final initialized = await LocationService.initializeLocationServices();

      if (!initialized) {
        _error = 'فشل في تهيئة خدمات الموقع';
        notifyListeners();
        return false;
      }

      // بعد التهيئة الناجحة، تحديث بياناتنا
      await initializeLocation();
      return true;
    } catch (e) {
      _error = 'فشل في تهيئة خدمات الموقع: $e';
      print('❌ خطأ في التهيئة الكاملة: $e');
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    stopLocationTracking();
    _locationSubscription?.cancel();
    _updateLocationTimer?.cancel();
    super.dispose();
  }
}
