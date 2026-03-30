// lib/presentation/widgets/map/route_polyline.dart
import 'dart:math';

import 'package:delivery_app/core/theme/colors.dart';
import 'package:delivery_app/core/theme/text_styles.dart';
import 'package:delivery_app/data/models/location_model.dart';
import 'package:delivery_app/presentation/widgets/map/map_widget.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class RoutePolyline {
  final List<LocationModel> points;
  final Color color;
  final double width;
  final String polylineId;

  RoutePolyline({
    required this.points,
    this.color = Colors.blue,
    this.width = 4,
    required this.polylineId,
  });

  Polyline toGooglePolyline() {
    return Polyline(
      polylineId: PolylineId(polylineId),
      color: color,
      width: width.round(),
      points: points.map((point) => LatLng(point.lat, point.lng)).toList(),
    );
  }
}

class RoutePolylineWidget extends StatelessWidget {
  final List<LocationModel> routePoints;
  final LocationModel? currentLocation;
  final LocationModel? destination;
  final Color polylineColor;
  final bool showMarkers;

  const RoutePolylineWidget({
    Key? key,
    required this.routePoints,
    this.currentLocation,
    this.destination,
    this.polylineColor = Colors.blue,
    this.showMarkers = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final polylines = _createPolylines();
    final markers = _createMarkers();

    return MapWidget(
      currentLocation: currentLocation,
      markers: showMarkers ? markers : null,
      polylines: polylines,
      height: 300,
      interactive: true,
    );
  }

  Set<Polyline> _createPolylines() {
    if (routePoints.length < 2) return {};

    return {
      RoutePolyline(
        points: routePoints,
        color: polylineColor,
        polylineId: 'main_route',
      ).toGooglePolyline(),
    };
  }

  List<LocationModel> _createMarkers() {
    final markers = <LocationModel>[];

    if (currentLocation != null) {
      markers.add(currentLocation!);
    }

    if (destination != null) {
      markers.add(destination!);
    }

    // إضافة نقاط طريق إضافية إذا كانت موجودة
    if (routePoints.length > 2) {
      markers.addAll(routePoints.sublist(1, routePoints.length - 1));
    }

    return markers;
  }
}

// أداة لتحويل Polyline points
class PolylineUtils {
  static List<LatLng> decodePolyline(String encoded) {
    final List<LatLng> points = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      points.add(LatLng(lat / 1E5, lng / 1E5));
    }

    return points;
  }

  static double calculateRouteDistance(List<LatLng> points) {
    double totalDistance = 0.0;

    for (int i = 0; i < points.length - 1; i++) {
      totalDistance += _calculateDistance(
        points[i].latitude,
        points[i].longitude,
        points[i + 1].latitude,
        points[i + 1].longitude,
      );
    }

    return totalDistance;
  }

  static double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // كيلومتر

    final double dLat = _toRadians(lat2 - lat1);
    final double dLon = _toRadians(lon2 - lon1);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) * cos(_toRadians(lat2)) * sin(dLon / 2) * sin(dLon / 2);
    
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadius * c;
  }

  static double _toRadians(double degree) {
    return degree * pi / 180;
  }
}

// Widget لعرض معلومات المسار
class RouteInfoCard extends StatelessWidget {
  final double distance; // بالكيلومتر
  final int duration; // بالدقائق
  final String polylineString;

  const RouteInfoCard({
    Key? key,
    required this.distance,
    required this.duration,
    required this.polylineString,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final routePoints = PolylineUtils.decodePolyline(polylineString);
    final calculatedDistance = PolylineUtils.calculateRouteDistance(routePoints);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'معلومات المسار',
              style: TextStyles.heading3,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoItem(
                  icon: Icons.alt_route,
                  value: '${calculatedDistance.toStringAsFixed(1)} كم',
                  label: 'المسافة',
                ),
                _buildInfoItem(
                  icon: Icons.access_time,
                  value: '${duration.toString()} دقيقة',
                  label: 'الوقت المتوقع',
                ),
                _buildInfoItem(
                  icon: Icons.speed,
                  value: '${(calculatedDistance / duration * 60).toStringAsFixed(1)} كم/س',
                  label: 'متوسط السرعة',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyles.bodyLarge.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyles.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}