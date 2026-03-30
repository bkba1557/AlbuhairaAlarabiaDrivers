// ignore_for_file: unused_field

import 'package:delivery_app/core/theme/colors.dart';
import 'package:delivery_app/core/utils/extensions.dart';
import 'package:delivery_app/data/models/assigned_order_model.dart';
import 'package:delivery_app/domain/providers/order_provider.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({Key? key}) : super(key: key);

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  AssignedOrderModel? _order;
  bool _isLoading = true;
  late GoogleMapController _mapController;

  @override
  void initState() {
    super.initState();
    _loadOrderDetails();
  }

  Future<void> _loadOrderDetails() async {
    final orderId = ModalRoute.of(context)!.settings.arguments as String;

    try {
      final orderProvider = context.read<OrderProvider>();
      _order = await orderProvider.getOrderDetails(orderId);
    } catch (e) {
      // معالجة الخطأ
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تتبع الطلب'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _order == null
              ? const Center(child: Text('الطلب غير موجود'))
              : _buildTrackingView(),
    );
  }

  Widget _buildTrackingView() {
    return Column(
      children: [
        // معلومات الطلب
        _buildOrderInfo(),
        // خريطة التتبع
        Expanded(
          child: _buildMap(),
        ),
        // خط الزمن
        _buildTimeline(),
      ],
    );
  }

  Widget _buildOrderInfo() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'طلب #${_order!.orderNumber}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    _order!.description,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _order!.statusColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _order!.statusText,
                style: TextStyle(
                  color: _order!.statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMap() {
    final markers = <Marker>{};
    final polylines = <Polyline>{};

    // إضافة علامة موقع التسليم
    if (_order!.deliveryLocation.lat != 0 &&
        _order!.deliveryLocation.lng != 0) {
      markers.add(
        Marker(
          markerId: const MarkerId('delivery'),
          position: LatLng(
            _order!.deliveryLocation.lat,
            _order!.deliveryLocation.lng,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: InfoWindow(
            title: 'موقع التسليم',
            snippet: _order!.deliveryLocation.address,
          ),
        ),
      );
    }

    // إضافة نقاط التتبع من سجل الطلب
    _order!.tracking.asMap().forEach((index, track) {
      if (track.location?.lat != null && track.location?.lng != null) {
        markers.add(
          Marker(
            markerId: MarkerId('track_$index'),
            position: LatLng(track.location!.lat, track.location!.lng),
            icon: BitmapDescriptor.defaultMarkerWithHue(
                index == _order!.tracking.length - 1
                    ? BitmapDescriptor.hueGreen
                    : BitmapDescriptor.hueOrange),
            infoWindow: InfoWindow(
              title: track.note!,
              snippet: track.note ?? track.timestamp.formattedDateTime,
            ),
          ),
        );
      }
    });

    // إنشاء مسار من نقاط التتبع
    final trackPoints = _order!.tracking
        .where((track) =>
            track.location?.lat != null && track.location?.lng != null)
        .map((track) => LatLng(track.location!.lat, track.location!.lng))
        .toList();

    if (trackPoints.length > 1) {
      polylines.add(
        Polyline(
          polylineId: const PolylineId('route'),
          points: trackPoints,
          color: AppColors.primary,
          width: 3,
        ),
      );
    }

    final initialPosition = trackPoints.isNotEmpty
        ? trackPoints.last
        : (_order!.deliveryLocation.lat != 0 &&
                _order!.deliveryLocation.lng != 0
            ? LatLng(_order!.deliveryLocation.lat, _order!.deliveryLocation.lng)
            : const LatLng(24.7136, 46.6753)); // الرياض كموقع افتراضي

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: GoogleMap(
          initialCameraPosition: CameraPosition(
            target: initialPosition,
            zoom: 14,
          ),
          markers: markers,
          polylines: polylines,
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          zoomControlsEnabled: false,
          onMapCreated: (GoogleMapController controller) {
            _mapController = controller;
          },
        ),
      ),
    );
  }

  Widget _buildTimeline() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'خط سير الطلب',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (_order!.tracking.isEmpty)
            const Text('لا توجد معلومات تتبع',
                style: TextStyle(color: Colors.grey))
          else
            ..._order!.tracking.map((tracking) => _buildTimelineItem(tracking)),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(OrderTracking tracking) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _getTimelineColor(tracking.status),
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 2,
                height: 40,
                color: Colors.grey[300],
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tracking.note!,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (tracking.note != null && tracking.note!.isNotEmpty)
                  Text(
                    tracking.note!,
                    style: const TextStyle(color: Colors.grey),
                  ),
                Text(
                  tracking.timestamp.formattedDateTime,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getTimelineColor(String status) {
    switch (status) {
      case 'assigned_to_driver':
        return Colors.blue;
      case 'picked_up':
        return Colors.green;
      case 'in_transit':
        return Colors.orange;
      case 'delivered':
        return Colors.purple;
      case 'completed':
        return Colors.teal;
      default:
        return AppColors.primary;
    }
  }
}
