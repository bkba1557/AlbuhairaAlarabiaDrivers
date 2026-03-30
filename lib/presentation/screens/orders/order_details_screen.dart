import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:delivery_app/data/models/assigned_order_model.dart';
import 'package:delivery_app/domain/providers/location_provider.dart';
import 'package:delivery_app/domain/providers/order_provider.dart';
import 'package:delivery_app/domain/providers/language_provider.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String? orderId;
  final AssignedOrderModel? order;

  const OrderDetailsScreen({
    Key? key,
    this.orderId,
    this.order,
  }) : super(key: key);

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  AssignedOrderModel? _order;
  bool _isLoading = true;
  String? _error;
  bool _isUpdatingStatus = false;

  @override
  void initState() {
    super.initState();
    _initializeOrder();
  }

  Future<void> _initializeOrder() async {
    // إذا كان الطلب مرسلاً مباشرة
    if (widget.order != null) {
      setState(() {
        _order = widget.order;
        _isLoading = false;
      });
      return;
    }

    // جلب orderId من الـ arguments
    final orderId =
        widget.orderId ?? ModalRoute.of(context)?.settings.arguments as String?;

    if (orderId == null || orderId.isEmpty) {
      setState(() {
        _error = 'رقم الطلب غير موجود';
        _isLoading = false;
      });
      return;
    }

    await _fetchOrder(orderId);
  }

  Future<void> _fetchOrder(String orderId) async {
    try {
      final orderProvider = context.read<OrderProvider>();
      final order = await orderProvider.getOrderDetails(orderId);

      if (mounted) {
        setState(() {
          _order = order;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'فشل تحميل الطلب: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _refreshOrder() async {
    if (_order == null) return;

    setState(() => _isLoading = true);
    await _fetchOrder(_order!.id);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              _order != null
                  ? '${languageProvider.translate('order_details')} #${_order!.orderNumber}'
                  : languageProvider.translate('order_details'),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _refreshOrder,
              ),
            ],
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? _buildErrorState(languageProvider)
                  : _order == null
                      ? _buildEmptyState(languageProvider)
                      : _buildOrderDetails(languageProvider),
        );
      },
    );
  }

  Widget _buildErrorState(LanguageProvider languageProvider) {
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
              _error!,
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _refreshOrder,
              child: Text(languageProvider.translate('retry')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(LanguageProvider languageProvider) {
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
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderDetails(LanguageProvider languageProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // بطاقة حالة الطلب
          _buildOrderStatusCard(languageProvider),
          const SizedBox(height: 16),

          // معلومات العميل
          _buildCustomerInfoCard(languageProvider),
          const SizedBox(height: 16),

          // معلومات التوصيل
          _buildDeliveryInfoCard(languageProvider),
          const SizedBox(height: 16),

          // معلومات الطلب
          _buildOrderInfoCard(languageProvider),
          const SizedBox(height: 16),

          // معلومات التسعير
          _buildPricingInfoCard(languageProvider),
          const SizedBox(height: 16),

          // معلومات التتبع
          _buildTrackingInfoCard(languageProvider),
          const SizedBox(height: 16),

          // أزرار الإجراءات
          _buildActionButtons(languageProvider),
        ],
      ),
    );
  }

  Widget _buildOrderStatusCard(LanguageProvider languageProvider) {
    return Container(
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
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'طلب #${_order!.orderNumber}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _order!.statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border:
                      Border.all(color: _order!.statusColor.withOpacity(0.3)),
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
          const SizedBox(height: 8),
          Text(
            _order!.description,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                _formatDateTime(_order!.createdAt),
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerInfoCard(LanguageProvider languageProvider) {
    return Container(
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
          Text(
            languageProvider.translate('customer_info'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            icon: Icons.person,
            label: languageProvider.translate('customer_name'),
            value: _order!.customerName,
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            icon: Icons.phone,
            label: languageProvider.translate('phone'),
            value: _order!.customerPhone,
            isPhone: true,
          ),
          if (_order!.customerEmail != null &&
              _order!.customerEmail!.isNotEmpty)
            Column(
              children: [
                const SizedBox(height: 8),
                _buildInfoRow(
                  icon: Icons.email,
                  label: languageProvider.translate('email'),
                  value: _order!.customerEmail!,
                  valueColor: Colors.blue,
                ),
              ],
            ),
          if (_order!.customerNotes != null &&
              _order!.customerNotes!.isNotEmpty)
            Column(
              children: [
                const SizedBox(height: 8),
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
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _order!.customerNotes!,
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

  Widget _buildDeliveryInfoCard(LanguageProvider languageProvider) {
    return Container(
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
          Text(
            languageProvider.translate('delivery_info'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on, color: Colors.blue, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      languageProvider.translate('delivery_location'),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _order!.deliveryLocation.address,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_order!.vehicleInfo != null && _order!.vehicleInfo!.hasInfo)
            Column(
              children: [
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.directions_car,
                        color: Colors.green, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _order!.vehicleInfo!.displayText,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildOrderInfoCard(LanguageProvider languageProvider) {
    return Container(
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
          Text(
            languageProvider.translate('order_info'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          // نوع الخدمة
          _buildInfoRow(
            icon: _order!.isFuelOrder
                ? Icons.local_gas_station
                : Icons.local_shipping,
            label: languageProvider.translate('service_type'),
            value: _order!.isFuelOrder
                ? languageProvider.translate('fuel_delivery')
                : languageProvider.translate('delivery_service'),
          ),

          // تفاصيل الوقود إذا كان طلب وقود
          if (_order!.isFuelOrder && _order!.fuelDetails != null)
            Column(
              children: [
                const SizedBox(height: 8),
                _buildInfoRow(
                  icon: Icons.water_drop,
                  label: languageProvider.translate('fuel_type'),
                  value: _order!.fuelDetails!.fuelTypeName ??
                      _order!.fuelDetails!.fuelType,
                ),
                const SizedBox(height: 8),
                _buildInfoRow(
                  icon: Icons.format_list_numbered,
                  label: languageProvider.translate('fuel_amount'),
                  value:
                      '${_order!.fuelDetails!.fuelLiters.toStringAsFixed(1)} ${languageProvider.translate('liters')}',
                ),
              ],
            ),

          // حالة الدفع
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    _order!.isPaid ? Icons.check_circle : Icons.payment,
                    size: 20,
                    color: _order!.isPaid ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    languageProvider.translate('payment_status'),
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
              Text(
                _order!.payment.statusText,
                style: TextStyle(
                  color: _order!.isPaid ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPricingInfoCard(LanguageProvider languageProvider) {
    return Container(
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
          Text(
            languageProvider.translate('pricing_details'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          // التكلفة الأساسية
          _buildPriceRow(
            label: languageProvider.translate('order_total'),
            value: _order!.totalAmount,
            isMain: true,
          ),
          const SizedBox(height: 8),

          // رسوم التوصيل
          _buildPriceRow(
            label: languageProvider.translate('delivery_fee'),
            value: _order!.pricing.serviceFee,
          ),
          const SizedBox(height: 8),

          // مبلغ الوقود إذا كان طلب وقود
          if (_order!.isFuelOrder && _order!.fuelDetails != null)
            Column(
              children: [
                _buildPriceRow(
                  label: _order!.fuelDetails!.fuelTypeName ??
                      _order!.fuelDetails!.fuelType,
                  value: _order!.fuelDetails!.fuelLiters *
                      _order!.pricing.fuelPricePerLiter,
                ),
                const SizedBox(height: 8),
              ],
            ),

          const Divider(),
          const SizedBox(height: 8),

          // أرباح السائق
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF00D4FF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  languageProvider.translate('your_earnings'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${(_order!.totalAmount * 0.7).toStringAsFixed(2)} ${languageProvider.translate('currency')}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00D4FF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackingInfoCard(LanguageProvider languageProvider) {
    return Container(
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
          Text(
            languageProvider.translate('order_tracking'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          if (_order!.tracking.isEmpty)
            Text(
              languageProvider.translate('no_tracking_info'),
              style: const TextStyle(color: Colors.grey),
            )
          else
            Column(
              children: _order!.tracking.map((tracking) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getTrackingStatusText(
                                  tracking.status), // ✅ تم التصحيح هنا
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            if (tracking.note != null &&
                                tracking.note!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  tracking.note!,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                _formatTime(tracking.timestamp),
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(LanguageProvider languageProvider) {
    final orderProvider = context.read<OrderProvider>();

    return Container(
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
        children: [
          // يمكن قبول الطلب
          if (_order!.canBeAccepted)
            ElevatedButton(
              onPressed: _isUpdatingStatus
                  ? null
                  : () => _acceptOrder(
                        _order!, // ✅ الصحيح
                        orderProvider,
                        languageProvider,
                      ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00D4FF),
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isUpdatingStatus
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      languageProvider.translate('accept_order'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
            ),

          // يمكن استلام الطلب
          if (_order!.canBePickedUp)
            Column(
              children: [
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _isUpdatingStatus
                      ? null
                      : () => _pickUpOrder(orderProvider, languageProvider),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF9800),
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isUpdatingStatus
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          languageProvider.translate('pick_up_order'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                ),
              ],
            ),

          // يمكن بدء التوصيل
          if (_order!.status == 'picked_up')
            Column(
              children: [
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _isUpdatingStatus
                      ? null
                      : () => _startDelivery(orderProvider, languageProvider),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2196F3),
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isUpdatingStatus
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          languageProvider.translate('start_delivery'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                ),
              ],
            ),

          // يمكن تسليم الطلب
          if (_order!.canBeDelivered)
            Column(
              children: [
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _isUpdatingStatus
                      ? null
                      : () =>
                          _showDeliverDialog(orderProvider, languageProvider),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CAF50),
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isUpdatingStatus
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          languageProvider.translate('deliver_order'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                ),
              ],
            ),

          // زر الاتصال بالعميل
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => _callCustomer(_order!.customerPhone),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.blue,
              side: const BorderSide(color: Colors.blue),
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.phone, size: 20),
                const SizedBox(width: 8),
                Text(languageProvider.translate('call_customer')),
              ],
            ),
          ),

          // زر المحادثة
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => _openChat(),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.purple,
              side: const BorderSide(color: Colors.purple),
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.chat, size: 20),
                const SizedBox(width: 8),
                Text(languageProvider.translate('open_chat')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color valueColor = Colors.black,
    bool isPhone = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 2),
              if (isPhone)
                InkWell(
                  onTap: () => _callCustomer(value),
                  child: Text(
                    value,
                    style: const TextStyle(
                      color: Colors.blue,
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
    );
  }

  Widget _buildPriceRow({
    required String label,
    required double value,
    bool isMain = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isMain ? 15 : 13,
            color: isMain ? Colors.black : Colors.grey,
            fontWeight: isMain ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          '${value.toStringAsFixed(2)} ر.س',
          style: TextStyle(
            fontSize: isMain ? 16 : 14,
            color: isMain ? Colors.green : Colors.black,
            fontWeight: isMain ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} يوم';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ساعة';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} دقيقة';
    }
    return 'الآن';
  }

  // ✅ دالة مساعدة للحصول على نص حالة التتبع
  String _getTrackingStatusText(String status) {
    const statusMap = {
      'pending': 'معلق',
      'approved': 'مقبول',
      'assigned_to_driver': 'مخصص للسائق',
      'picked_up': 'تم الاستلام',
      'on_the_way': 'في الطريق',
      'in_transit': 'قيد التوصيل',
      'fueling': 'قيد التعبئة',
      'delivered': 'تم التسليم',
      'completed': 'مكتمل',
    };
    return statusMap[status] ?? status;
  }

  Future<void> _acceptOrder(
    AssignedOrderModel order,
    OrderProvider orderProvider,
    LanguageProvider languageProvider,
  ) async {
    if (!mounted) return;

    setState(() {
      _isUpdatingStatus = true;
    });

    try {
      final AssignedOrderModel? acceptedOrder =
          await orderProvider.acceptOrder(order);

      if (!mounted) return;

      if (acceptedOrder != null) {
        // 🔄 تحديث بيانات الطلب / القوائم
        await _refreshOrder();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(languageProvider.translate('order_accepted_success')),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              orderProvider.error ??
                  languageProvider.translate('accept_failed'),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (!mounted) return;

      setState(() {
        _isUpdatingStatus = false;
      });
    }
  }

  Future<void> _pickUpOrder(
      OrderProvider orderProvider, LanguageProvider languageProvider) async {
    final locationProvider = context.read<LocationProvider>();
    final currentLocation = locationProvider.currentLocation;

    setState(() => _isUpdatingStatus = true);

    try {
      final success = await orderProvider.pickUpOrder(
        _order!.id,
        lat: currentLocation?.lat,
        lng: currentLocation?.lng,
      );

      if (success && mounted) {
        await _refreshOrder();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(languageProvider.translate('order_picked_up_success')),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdatingStatus = false);
      }
    }
  }

  Future<void> _startDelivery(
      OrderProvider orderProvider, LanguageProvider languageProvider) async {
    final locationProvider = context.read<LocationProvider>();
    final currentLocation = locationProvider.currentLocation;

    setState(() => _isUpdatingStatus = true);

    try {
      final success = await orderProvider.updateOrderStatus(
        orderId: _order!.id,
        status: 'on_the_way',
        note: 'بدأ التوصيل',
        lat: currentLocation?.lat,
        lng: currentLocation?.lng,
      );

      if (success && mounted) {
        await _refreshOrder();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(languageProvider.translate('delivery_started')),
            backgroundColor: Colors.blue,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdatingStatus = false);
      }
    }
  }

  void _showDeliverDialog(
      OrderProvider orderProvider, LanguageProvider languageProvider) {
    showDialog(
      context: context,
      builder: (context) => _DeliveryConfirmationDialog(
        orderNumber: _order!.orderNumber,
        onConfirm: (deliveryCode) async {
          await _deliverOrder(orderProvider, languageProvider, deliveryCode);
        },
      ),
    );
  }

  Future<void> _deliverOrder(OrderProvider orderProvider,
      LanguageProvider languageProvider, String deliveryCode) async {
    setState(() => _isUpdatingStatus = true);

    try {
      final success =
          await orderProvider.deliverOrder(_order!.id, deliveryCode);

      if (success && mounted) {
        await _refreshOrder();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(languageProvider.translate('order_delivered_success')),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdatingStatus = false);
      }
    }
  }

  void _callCustomer(String phoneNumber) {
    // TODO: تفعيل الاتصال الهاتفي
    print('الاتصال بالعميل: $phoneNumber');
  }

  void _openChat() {
    Navigator.pushNamed(
      context,
      '/chat',
      arguments: {
        'orderId': _order!.id,
        'customerId': _order!.customerId,
        'customerName': _order!.customerName,
      },
    );
  }
}

// ============ نافذة تأكيد التسليم ============
class _DeliveryConfirmationDialog extends StatefulWidget {
  final String orderNumber;
  final Function(String) onConfirm;

  const _DeliveryConfirmationDialog({
    Key? key,
    required this.orderNumber,
    required this.onConfirm,
  }) : super(key: key);

  @override
  State<_DeliveryConfirmationDialog> createState() =>
      __DeliveryConfirmationDialogState();
}

class __DeliveryConfirmationDialogState
    extends State<_DeliveryConfirmationDialog> {
  final TextEditingController _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: const Text(
        'تأكيد التسليم',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'أدخل رمز التسليم للطلب #${widget.orderNumber}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _codeController,
              decoration: const InputDecoration(
                hintText: 'مثال: ABC123',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.all(16),
              ),
              style: const TextStyle(fontSize: 16, letterSpacing: 2),
              textAlign: TextAlign.center,
              maxLength: 6,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'يرجى إدخال رمز التسليم';
                }
                if (value.length != 6) {
                  return 'الرمز يجب أن يكون 6 أحرف';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            const Text(
              'تأكد من مطابقة الرمز مع العميل',
              style: TextStyle(color: Colors.amber, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.onConfirm(_codeController.text.toUpperCase());
              Navigator.pop(context);
            }
          },
          child: const Text('تأكيد التسليم'),
        ),
      ],
    );
  }
}
