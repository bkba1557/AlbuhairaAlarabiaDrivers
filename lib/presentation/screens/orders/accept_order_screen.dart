import 'dart:math';
import 'package:delivery_app/domain/providers/language_provider.dart';
import 'package:delivery_app/domain/providers/location_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:delivery_app/data/models/assigned_order_model.dart';
import 'package:delivery_app/domain/providers/order_provider.dart';

class AcceptOrderScreen extends StatefulWidget {
  final String orderId;
  final String? orderType;

  const AcceptOrderScreen({
    Key? key,
    required this.orderId,
    this.orderType,
  }) : super(key: key);

  @override
  State<AcceptOrderScreen> createState() => _AcceptOrderScreenState();
}

class _AcceptOrderScreenState extends State<AcceptOrderScreen> {
  bool _isAccepting = false;
  bool _isLoading = true;
  String? _errorMessage;
  AssignedOrderModel? _order;

  @override
  void initState() {
    super.initState();
    _loadOrderDetails();
  }

  Future<void> _loadOrderDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final orderProvider = context.read<OrderProvider>();
      final order = await orderProvider.getOrderDetails(widget.orderId);

      setState(() {
        _order = order;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'فشل في تحميل بيانات الطلب: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(languageProvider.translate('accept_order')),
            backgroundColor: const Color(0xFF0A0A0A),
            elevation: 0,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          backgroundColor: const Color(0xFF0A0A0A),
          body: _buildBody(languageProvider),
        );
      },
    );
  }

  Widget _buildBody(LanguageProvider languageProvider) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              color: Color(0xFF00D4FF),
            ),
            const SizedBox(height: 16),
            Text(
              languageProvider.translate('loading_order_details'),
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 20),
              Text(
                _errorMessage!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loadOrderDetails,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00D4FF),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  languageProvider.translate('retry'),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  languageProvider.translate('back_to_orders'),
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_order == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 20),
            Text(
              languageProvider.translate('order_not_found'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00D4FF),
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                languageProvider.translate('back'),
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }

    return _buildOrderAcceptance(_order!, languageProvider);
  }

  Widget _buildOrderAcceptance(
      AssignedOrderModel order, LanguageProvider languageProvider) {
    final locationProvider = context.read<LocationProvider>();
    final currentLocation = locationProvider.currentLocation;

    double distance = 0.0;
    String estimatedTime = '';

    if (currentLocation != null) {
      distance = _calculateDistance(
        currentLocation.lat,
        currentLocation.lng,
        order.deliveryLocation.lat,
        order.deliveryLocation.lng,
      );
      estimatedTime = _calculateTime(distance, languageProvider);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // حالة الطلب
          _buildOrderStatusCard(order, languageProvider),
          const SizedBox(height: 16),

          // تفاصيل الطلب
          _buildOrderDetailsCard(order, languageProvider),
          const SizedBox(height: 16),

          // معلومات العميل
          _buildCustomerInfoCard(order, languageProvider),
          const SizedBox(height: 16),

          // معلومات الموقع
          _buildLocationInfoCard(
              order, distance, estimatedTime, languageProvider),
          const SizedBox(height: 16),

          // التكلفة والأرباح
          _buildPricingInfoCard(order, languageProvider),
          const SizedBox(height: 24),

          // أزرار الإجراء
          _buildActionButtons(order, languageProvider),

          const SizedBox(height: 20),

          // معلومات إضافية
          _buildAdditionalInfo(order, languageProvider),
        ],
      ),
    );
  }

  Widget _buildOrderStatusCard(
      AssignedOrderModel order, LanguageProvider languageProvider) {
    final isReady = order.canBeAccepted;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isReady
                ? const Color(0xFF00D4FF).withOpacity(0.3)
                : Colors.grey.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isReady
                  ? const Color(0xFF00D4FF).withOpacity(0.1)
                  : Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.local_shipping,
              color: isReady ? const Color(0xFF00D4FF) : Colors.grey,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isReady
                      ? languageProvider.translate('order_ready_for_acceptance')
                      : languageProvider.translate('order_unavailable'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isReady ? Colors.white : Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isReady
                      ? languageProvider.translate('accept_before_time')
                      : languageProvider.translate('order_already_assigned'),
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: order.statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              order.statusText,
              style: TextStyle(
                color: order.statusColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderDetailsCard(
      AssignedOrderModel order, LanguageProvider languageProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                languageProvider.translate('order_details'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF00D4FF).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '#${order.orderNumber}',
                  style: const TextStyle(
                    color: Color(0xFF00D4FF),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow(
            icon: Icons.category,
            label: languageProvider.translate('service_type'),
            value: order.isFuelOrder
                ? languageProvider.translate('fuel_delivery')
                : languageProvider.translate('delivery_service'),
          ),
          const SizedBox(height: 12),
          if (order.isFuelOrder && order.fuelDetails != null)
            Column(
              children: [
                _buildInfoRow(
                  icon: Icons.local_gas_station,
                  label: languageProvider.translate('fuel_type'),
                  value: order.fuelDetails!.fuelTypeName ??
                      order.fuelDetails!.fuelType,
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  icon: Icons.water_drop,
                  label: languageProvider.translate('fuel_amount'),
                  value:
                      '${order.fuelDetails!.fuelLiters.toStringAsFixed(1)} ${languageProvider.translate('liters')}',
                ),
                const SizedBox(height: 12),
              ],
            ),
          _buildInfoRow(
            icon: Icons.description,
            label: languageProvider.translate('description'),
            value: order.description,
            valueColor: Colors.grey,
          ),
          if (order.vehicleInfo != null && order.vehicleInfo!.hasInfo)
            Column(
              children: [
                const SizedBox(height: 12),
                _buildInfoRow(
                  icon: Icons.directions_car,
                  label: languageProvider.translate('vehicle_info'),
                  value: order.vehicleInfo!.displayText,
                  valueColor: Colors.grey,
                ),
              ],
            ),
          if (order.customerNotes != null && order.customerNotes!.isNotEmpty)
            Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.amber.withOpacity(0.3)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: Colors.amber,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          order.customerNotes!,
                          style: const TextStyle(
                            color: Colors.amber,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildCustomerInfoCard(
      AssignedOrderModel order, LanguageProvider languageProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            languageProvider.translate('customer_info'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow(
            icon: Icons.person,
            label: languageProvider.translate('customer_name'),
            value: order.customerName,
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            icon: Icons.phone,
            label: languageProvider.translate('phone'),
            value: order.customerPhone,
            isPhone: true,
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            icon: Icons.access_time,
            label: languageProvider.translate('order_time'),
            value: _formatDateTime(order.createdAt),
            valueColor: Colors.grey,
          ),
        ],
      ),
    );
  }

  Widget _buildLocationInfoCard(
    AssignedOrderModel order,
    double distance,
    String estimatedTime,
    LanguageProvider languageProvider,
  ) {
    final hasDistance = distance > 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            languageProvider.translate('delivery_location'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on,
                color: Color(0xFF00D4FF),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.deliveryLocation.address,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (hasDistance)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00D4FF).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.directions,
                                  size: 14,
                                  color: Color(0xFF00D4FF),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${distance.toStringAsFixed(1)} ${languageProvider.translate('km')}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF00D4FF),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  size: 14,
                                  color: Colors.green,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  estimatedTime,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    if (!hasDistance)
                      Text(
                        languageProvider.translate('location_unavailable'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPricingInfoCard(
      AssignedOrderModel order, LanguageProvider languageProvider) {
    final driverPercentage = order.isPaid ? 0.7 : 0.0; // 70% إذا تم الدفع
    final driverEarnings = order.totalAmount * driverPercentage;
    final platformFee = order.totalAmount * 0.3; // 30% للمنصة

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            languageProvider.translate('pricing_details'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),

          // تفاصيل التكلفة
          _buildPriceRow(
            label: languageProvider.translate('order_total'),
            value: order.totalAmount,
            isMain: true,
            languageProvider: languageProvider,
          ),
          const SizedBox(height: 8),

          if (order.isFuelOrder && order.fuelDetails != null)
            Column(
              children: [
                _buildPriceRow(
                  label:
                      '${order.fuelDetails!.fuelTypeName ?? order.fuelDetails!.fuelType} (${order.fuelDetails!.fuelLiters.toStringAsFixed(1)} لتر)',
                  value: order.fuelDetails!.fuelLiters *
                      order.pricing.fuelPricePerLiter,
                  isSub: true,
                  languageProvider: languageProvider,
                ),
                const SizedBox(height: 8),
              ],
            ),

          _buildPriceRow(
            label: languageProvider.translate('delivery_fee'),
            value: order.pricing.serviceFee,
            isSub: true,
            languageProvider: languageProvider,
          ),
          const SizedBox(height: 8),

          _buildPriceRow(
            label: languageProvider.translate('platform_fee'),
            value: platformFee,
            isSub: true,
            valueColor: Colors.grey,
            languageProvider: languageProvider,
          ),

          const Divider(
            color: Colors.white24,
            height: 32,
            thickness: 1,
          ),

          // أرباح السائق
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  const Color(0xFF00D4FF),
                  Colors.blue.shade600,
                ],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      languageProvider.translate('your_earnings'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.isPaid
                          ? languageProvider.translate('after_platform_fee')
                          : languageProvider.translate('after_payment'),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${driverEarnings.toStringAsFixed(2)} ${languageProvider.translate('currency')}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (!order.isPaid)
                      Text(
                        languageProvider.translate('pending_payment'),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
      AssignedOrderModel order, LanguageProvider languageProvider) {
    final locationProvider = context.read<LocationProvider>();
    final hasLocation = locationProvider.currentLocation != null;
    final canAccept = order.canBeAccepted && hasLocation;

    return Column(
      children: [
        if (!hasLocation)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.warning,
                  color: Colors.orange,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    languageProvider.translate('enable_location_for_accept'),
                    style: const TextStyle(
                      color: Colors.orange,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (!order.canBeAccepted && hasLocation)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    order.driverId!.isNotEmpty
                        ? languageProvider.translate('order_already_assigned')
                        : languageProvider.translate('order_unavailable'),
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        if (_isAccepting)
          LinearProgressIndicator(
            value: null,
            color: const Color(0xFF00D4FF),
            backgroundColor: Colors.transparent,
            minHeight: 2,
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _isAccepting
                    ? null
                    : () => _rejectOrder(order, languageProvider),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  backgroundColor: Colors.black.withOpacity(0.3),
                ),
                child: Text(languageProvider.translate('reject')),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: _isAccepting || !canAccept
                    ? null
                    : () => _acceptOrder(order, languageProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: canAccept
                      ? const Color(0xFF00D4FF)
                      : Colors.grey.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: _isAccepting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        languageProvider.translate('accept_order'),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            languageProvider.translate('accept_agreement'),
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildAdditionalInfo(
      AssignedOrderModel order, LanguageProvider languageProvider) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                size: 16,
                color: Colors.grey,
              ),
              const SizedBox(width: 8),
              Text(
                languageProvider.translate('important_notes'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            languageProvider.translate('accept_order_notes'),
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 11,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          if (order.customerNotes != null && order.customerNotes!.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(
                  languageProvider.translate('customer_notes'),
                  style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  order.customerNotes!,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color valueColor = Colors.white,
    bool isPhone = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: Colors.grey,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                if (isPhone)
                  InkWell(
                    onTap: () => _callCustomer(value),
                    child: Text(
                      value,
                      style: const TextStyle(
                        color: Color(0xFF00D4FF),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else
                  Text(
                    value,
                    style: TextStyle(
                      color: valueColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow({
    required String label,
    required double value,
    bool isMain = false,
    bool isSub = false,
    Color valueColor = Colors.white,
    required LanguageProvider languageProvider,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: isSub ? Colors.grey : Colors.white,
                fontSize: isMain ? 15 : 13,
                fontWeight: isMain ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            '${value.toStringAsFixed(2)} ${languageProvider.translate('currency')}',
            style: TextStyle(
              color: valueColor,
              fontSize: isMain ? 16 : 13,
              fontWeight: isMain ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // كيلومتر
    final double dLat = _toRadians(lat2 - lat1);
    final double dLon = _toRadians(lon2 - lon1);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  double _toRadians(double degree) {
    return degree * pi / 180;
  }

  String _calculateTime(double distance, LanguageProvider languageProvider) {
    // متوسط سرعة 30 كم/ساعة في المدينة
    final timeInMinutes = (distance / 0.5).ceil(); // 0.5 كم/دقيقة = 30 كم/ساعة

    if (timeInMinutes < 60) {
      return '$timeInMinutes ${languageProvider.translate('minutes')}';
    } else {
      final hours = timeInMinutes ~/ 60;
      final minutes = timeInMinutes % 60;
      if (minutes > 0) {
        return '$hours ${languageProvider.translate('hours')} $minutes ${languageProvider.translate('minutes')}';
      } else {
        return '$hours ${languageProvider.translate('hours')}';
      }
    }
  }

  void _callCustomer(String phoneNumber) {
    // TODO: تفعيل الاتصال الهاتفي
    print('الاتصال بالعميل: $phoneNumber');
    // يمكن استخدام: launch('tel:$phoneNumber');
  }

  Future<void> _acceptOrder(
      AssignedOrderModel order, LanguageProvider languageProvider) async {
    setState(() => _isAccepting = true);

    try {
      final orderProvider = context.read<OrderProvider>();
      final acceptedOrder = await orderProvider.acceptOrder(order);

      if (acceptedOrder != null && context.mounted) {
        _showSuccessMessage(languageProvider);
        _navigateToActiveOrders();
      } else {
        final error =
            orderProvider.error ?? languageProvider.translate('accept_failed');
        _showErrorMessage(languageProvider, error);
      }
    } catch (e) {
      _showErrorMessage(languageProvider, 'خطأ: $e');
    } finally {
      if (mounted) {
        setState(() => _isAccepting = false);
      }
    }
  }

  Future<void> _rejectOrder(
      AssignedOrderModel order, LanguageProvider languageProvider) async {
    final shouldReject = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          languageProvider.translate('reject_order'),
          style: const TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.warning_amber,
              color: Colors.orange,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              languageProvider.translate('confirm_reject_order'),
              style: const TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '#${order.orderNumber}',
              style: const TextStyle(
                color: Color(0xFF00D4FF),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(
              foregroundColor: Colors.grey,
            ),
            child: Text(languageProvider.translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(languageProvider.translate('reject')),
          ),
        ],
      ),
    );

    if (shouldReject == true) {
      Navigator.pop(context);
    }
  }

  void _showSuccessMessage(LanguageProvider languageProvider) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                languageProvider.translate('order_accepted_success'),
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  void _showErrorMessage(LanguageProvider languageProvider, String? error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                error ?? languageProvider.translate('accept_failed'),
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  void _navigateToActiveOrders() {
    Navigator.pop(context);
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/driver/active-orders',
      (route) => route.settings.name == '/driver/home',
    );
  }
}
