// lib/presentation/screens/main/map_screen.dart
import 'package:delivery_app/core/theme/colors.dart';
import 'package:delivery_app/domain/providers/location_provider.dart';
import 'package:delivery_app/domain/providers/order_provider.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  void _initializeMap() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateMarkers();
    });
  }

  void _updateMarkers() {
    final locationProvider = context.read<LocationProvider>();
    final orderProvider = context.read<OrderProvider>();

    _markers.clear();
    _polylines.clear();

    // إضافة علامة موقع السائق
    if (locationProvider.currentLocation != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('driver_location'),
          position: LatLng(
            locationProvider.currentLocation!.lat,
            locationProvider.currentLocation!.lng,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'موقعك الحالي'),
        ),
      );
    }

    // إضافة علامات الطلبات النشطة
    for (final order in orderProvider.activeOrders) {
      _markers.add(
        Marker(
          markerId: MarkerId('order_${order.id}'),
          position: LatLng(
            order.deliveryLocation.lat,
            order.deliveryLocation.lng,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: InfoWindow(
            title: 'طلب #${order.orderNumber}',
            snippet: order.deliveryLocation.address,
          ),
        ),
      );

      // رسم خط من موقع السائق إلى موقع التسليم
      if (locationProvider.currentLocation != null) {
        _polylines.add(
          Polyline(
            polylineId: PolylineId('route_${order.id}'),
            color: AppColors.primary,
            width: 4,
            points: [
              LatLng(
                locationProvider.currentLocation!.lat,
                locationProvider.currentLocation!.lng,
              ),
              LatLng(
                order.deliveryLocation.lat,
                order.deliveryLocation.lng,
              ),
            ],
          ),
        );
      }
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الخريطة'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _moveToCurrentLocation,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _updateMarkers,
          ),
        ],
      ),
      body: Consumer<LocationProvider>(
        builder: (context, locationProvider, child) {
          if (locationProvider.currentLocation == null) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('جاري تحميل الخريطة...'),
                ],
              ),
            );
          }

          return GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: LatLng(
                locationProvider.currentLocation!.lat,
                locationProvider.currentLocation!.lng,
              ),
              zoom: 14,
            ),
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            compassEnabled: true,
            zoomControlsEnabled: false,
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'location_fab',
            onPressed: _moveToCurrentLocation,
            mini: true,
            child: const Icon(Icons.my_location),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: 'orders_fab',
            onPressed: () {
              Navigator.pushNamed(context, '/orders');
            },
            child: const Icon(Icons.list),
          ),
        ],
      ),
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _updateMarkers();
  }

  void _moveToCurrentLocation() {
    final locationProvider = context.read<LocationProvider>();
    if (_mapController != null && locationProvider.currentLocation != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLng(
          LatLng(
            locationProvider.currentLocation!.lat,
            locationProvider.currentLocation!.lng,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}