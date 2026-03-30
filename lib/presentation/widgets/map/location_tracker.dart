// lib/presentation/widgets/map/location_tracker.dart
// ignore_for_file: unused_field

import 'dart:async';

import 'package:delivery_app/core/theme/colors.dart';
import 'package:delivery_app/data/models/location_model.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class LocationTracker extends StatefulWidget {
  final bool autoStart;
  final ValueChanged<LocationModel>? onLocationUpdate;
  final Widget? child;

  const LocationTracker({
    Key? key,
    this.autoStart = true,
    this.onLocationUpdate,
    this.child,
  }) : super(key: key);

  @override
  State<LocationTracker> createState() => _LocationTrackerState();
}

class _LocationTrackerState extends State<LocationTracker> {
  StreamSubscription<Position>? _positionSubscription;
  bool _isTracking = false;
  LocationModel? _currentLocation;

  @override
  void initState() {
    super.initState();
    if (widget.autoStart) {
      _startTracking();
    }
  }

  Future<void> _startTracking() async {
    try {
      final hasPermission = await _checkLocationPermission();
      if (!hasPermission) {
        _showPermissionDialog();
        return;
      }

      _positionSubscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10, // متر
        ),
      ).listen(
        (Position position) {
          final newLocation = LocationModel(
            lat: position.latitude,
            lng: position.longitude,
            address: '',
            lastUpdated: DateTime.now(), coordinates: null,
          );

          setState(() {
            _currentLocation = newLocation;
            _isTracking = true;
          });

          widget.onLocationUpdate?.call(newLocation);
        },
        onError: (error) {
          _handleLocationError(error);
        },
      );
    } catch (e) {
      _handleLocationError(e);
    }
  }

  Future<bool> _checkLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    
    return permission == LocationPermission.whileInUse || 
           permission == LocationPermission.always;
  }

  void _stopTracking() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
    setState(() {
      _isTracking = false;
    });
  }

  void _handleLocationError(dynamic error) {
    print('Location tracking error: $error');
    setState(() {
      _isTracking = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('خطأ في تتبع الموقع: $error'),
        backgroundColor: AppColors.error,
      ),
    );
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('الإذن المطلوب'),
        content: const Text(
          'يحتاج التطبيق إلى إذن الموقع لتتبع موقعك وتقديم خدمة أفضل.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Geolocator.openAppSettings();
            },
            child: const Text('فتح الإعدادات'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // شريط حالة التتبع
        _buildTrackingStatus(),
        if (widget.child != null) widget.child!,
      ],
    );
  }

  Widget _buildTrackingStatus() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _isTracking ? AppColors.success.withOpacity(0.1) : AppColors.warning.withOpacity(0.1),
        border: Border(
          bottom: BorderSide(
            color: _isTracking ? AppColors.success : AppColors.warning,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            _isTracking ? Icons.location_on : Icons.location_off,
            color: _isTracking ? AppColors.success : AppColors.warning,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _isTracking ? 'جاري تتبع موقعك' : 'تتبع الموقع متوقف',
              style: TextStyle(
                fontSize: 12,
                color: _isTracking ? AppColors.success : AppColors.warning,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (_isTracking)
            TextButton(
              onPressed: _stopTracking,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
              ),
              child: Text(
                'إيقاف',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.error,
                ),
              ),
            )
          else
            TextButton(
              onPressed: _startTracking,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
              ),
              child: Text(
                'تشغيل',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.success,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    super.dispose();
  }
}

// نسخة مبسطة لمؤشر الموقع
class LocationIndicator extends StatelessWidget {
  final LocationModel? location;
  final bool isTracking;

  const LocationIndicator({
    Key? key,
    this.location,
    this.isTracking = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isTracking ? AppColors.success.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isTracking ? AppColors.success : Colors.grey,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isTracking ? Icons.location_on : Icons.location_off,
            color: isTracking ? AppColors.success : Colors.grey,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            isTracking ? 'مفعّل' : 'معطل',
            style: TextStyle(
              fontSize: 12,
              color: isTracking ? AppColors.success : Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}