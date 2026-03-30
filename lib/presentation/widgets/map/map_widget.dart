// lib/presentation/widgets/map/map_widget.dart
// ignore_for_file: unused_element

import 'package:delivery_app/core/theme/colors.dart';
import 'package:delivery_app/core/theme/text_styles.dart';
import 'package:delivery_app/data/models/location_model.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapWidget extends StatefulWidget {
  final LocationModel? currentLocation;
  final List<LocationModel>? markers;
  final Set<Polyline>? polylines;
  final bool showCurrentLocation;
  final bool interactive;
  final double? height;
  final VoidCallback? onMapCreated;
  final ValueChanged<LatLng>? onTap;

  const MapWidget({
    Key? key,
    this.currentLocation,
    this.markers,
    this.polylines,
    this.showCurrentLocation = true,
    this.interactive = true,
    this.height,
    this.onMapCreated,
    this.onTap,
  }) : super(key: key);

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  CameraPosition? _initialCameraPosition;

  @override
  void initState() {
    super.initState();
    _initializeCameraPosition();
  }

  void _initializeCameraPosition() {
    if (widget.currentLocation != null) {
      _initialCameraPosition = CameraPosition(
        target: LatLng(
          widget.currentLocation!.lat,
          widget.currentLocation!.lng,
        ),
        zoom: 15,
      );
    } else {
      // موقع افتراضي (الرياض)
      _initialCameraPosition = const CameraPosition(
        target: LatLng(24.7136, 46.6753),
        zoom: 10,
      );
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    widget.onMapCreated?.call();
    _updateMarkers();
  }

  void _updateMarkers() {
    _markers.clear();

    // إضافة موقع المستخدم الحالي
    if (widget.showCurrentLocation && widget.currentLocation != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('current_location'),
          position: LatLng(
            widget.currentLocation!.lat,
            widget.currentLocation!.lng,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'موقعك الحالي'),
        ),
      );
    }

    // إضافة العلامات الإضافية
    if (widget.markers != null) {
      for (int i = 0; i < widget.markers!.length; i++) {
        final marker = widget.markers![i];
        _markers.add(
          Marker(
            markerId: MarkerId('marker_$i'),
            position: LatLng(marker.lat, marker.lng),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
            infoWindow: InfoWindow(title: marker.address),
          ),
        );
      }
    }

    setState(() {});
  }

  Future<void> _animateToLocation(LocationModel location) async {
    if (_mapController != null) {
      await _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(location.lat, location.lng),
          15,
        ),
      );
    }
  }

  Future<void> _fitBounds(List<LocationModel> locations) async {
    if (locations.length < 2 || _mapController == null) return;

    final LatLngBounds bounds = _calculateBounds(locations);
    await _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 50),
    );
  }

  LatLngBounds _calculateBounds(List<LocationModel> locations) {
    double west = locations.first.lng;
    double east = locations.first.lng;
    double north = locations.first.lat;
    double south = locations.first.lat;

    for (final location in locations) {
      if (location.lng < west) west = location.lng;
      if (location.lng > east) east = location.lng;
      if (location.lat > north) north = location.lat;
      if (location.lat < south) south = location.lat;
    }

    return LatLngBounds(
      southwest: LatLng(south, west),
      northeast: LatLng(north, east),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_initialCameraPosition == null) {
      return Container(
        height: widget.height ?? 200,
        color: Colors.grey[200],
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Container(
      height: widget.height ?? 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: GoogleMap(
          onMapCreated: _onMapCreated,
          initialCameraPosition: _initialCameraPosition!,
          markers: _markers,
          polylines: widget.polylines ?? {},
          myLocationEnabled: widget.showCurrentLocation,
          myLocationButtonEnabled: widget.interactive,
          zoomControlsEnabled: widget.interactive,
          scrollGesturesEnabled: widget.interactive,
          zoomGesturesEnabled: widget.interactive,
          tiltGesturesEnabled: widget.interactive,
          rotateGesturesEnabled: widget.interactive,
          onTap: widget.onTap,
        ),
      ),
    );
  }

  @override
  void didUpdateWidget(covariant MapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.currentLocation != oldWidget.currentLocation ||
        widget.markers != oldWidget.markers) {
      _updateMarkers();
    }

    if (widget.currentLocation != oldWidget.currentLocation &&
        widget.currentLocation != null) {
      _animateToLocation(widget.currentLocation!);
    }
  }
}

// نسخة مبسطة للخريطة
class SimpleMapPreview extends StatelessWidget {
  final LocationModel location;
  final double height;
  final VoidCallback? onTap;

  const SimpleMapPreview({
    Key? key,
    required this.location,
    this.height = 120,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.grey[200],
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Stack(
          children: [
            // يمكن استبدال هذا بصورة خريطة ثابتة
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.location_on,
                    color: AppColors.primary,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'عرض على الخريطة',
                    style: TextStyles.bodyMedium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${location.lat.toStringAsFixed(4)}, ${location.lng.toStringAsFixed(4)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}