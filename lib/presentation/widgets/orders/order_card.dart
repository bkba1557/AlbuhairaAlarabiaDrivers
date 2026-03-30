import 'package:flutter/material.dart';
import 'package:delivery_app/data/models/assigned_order_model.dart';
import 'package:delivery_app/domain/providers/language_provider.dart';
import 'package:intl/intl.dart';

class OrderCard extends StatelessWidget {
  final AssignedOrderModel order;
  final bool showActions;
  final VoidCallback? onAccept;
  final VoidCallback onViewDetails;
  final VoidCallback onTap;
  final VoidCallback? onStartDelivery;
  final VoidCallback? onCompleteDelivery;
  final LanguageProvider languageProvider;

  const OrderCard({
    Key? key,
    required this.order,
    required this.showActions,
    this.onAccept,
    required this.onViewDetails,
    required this.onTap,
    this.onStartDelivery,
    this.onCompleteDelivery,
    required this.languageProvider,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // رأس البطاقة
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '#${order.orderNumber}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: order.statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      order.statusText,
                      style: TextStyle(
                        color: order.statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // معلومات العميل
              Row(
                children: [
                  const Icon(Icons.person, size: 20, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      order.customerName,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.phone,
                        size: 20, color: Color(0xFF00D4FF)),
                    onPressed: () {
                      // فتح تطبيق الهاتف
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // معلومات العنوان
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.location_on, size: 20, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      order.deliveryLocation.address,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // معلومات الطلب
              Row(
                children: [
                  order.isFuelOrder
                      ? const Icon(Icons.local_gas_station,
                          size: 20, color: Colors.grey)
                      : const Icon(Icons.local_shipping,
                          size: 20, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      order.orderSummary,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  Text(
                    '${order.totalAmount.toStringAsFixed(2)} ر.س',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // أزرار التحكم
              if (showActions)
                _buildActionButtons(context)
              else
                _buildInfoRow(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    debugPrint('ORDER ACTION DEBUG => '
        'id=${order.id}, '
        'status=${order.status}, '
        'driverId=${order.driverId}');

    return Column(
      children: [
        // =============================
        //  زر قبول الطلب
        // =============================
        if (onAccept != null &&
            (order.status == 'ready_for_delivery' ||
                order.status == 'approved') &&
            (order.driverId == null || order.driverId!.isEmpty))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onAccept,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00D4FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  languageProvider.translate('accept'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

        // =============================
        //  زر استلام الطلب (Assigned → Picked up)
        // =============================
        if (onStartDelivery != null &&
            order.status == 'assigned_to_driver' &&
            order.driverId != null &&
            order.driverId!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onStartDelivery,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00FFA3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  languageProvider.translate('pickup_order'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

        // =============================
        //  زر بدء التوصيل → picked_up → on_the_way
        // =============================
        if (onStartDelivery != null &&
            order.driverId != null &&
            order.driverId!.isNotEmpty &&
            order.status != 'completed' &&
            order.status != 'cancelled')
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onStartDelivery,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00FFA3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  languageProvider.translate('start_delivery'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

        // =============================
        //  زر إكمال التوصيل → on_the_way/in_transit
        // =============================
        if (onCompleteDelivery != null &&
            (order.status == 'on_the_way' ||
                order.status == 'in_transit' ||
                order.status == 'fueling'))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onCompleteDelivery,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00FFA3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  languageProvider.translate('complete_delivery'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

        // =============================
        //  زر التفاصيل
        // =============================
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: onViewDetails,
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: const BorderSide(color: Color(0xFF00D4FF)),
            ),
            child: Text(
              languageProvider.translate('details'),
              style: const TextStyle(
                color: Color(0xFF00D4FF),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Icon(Icons.access_time, size: 14, color: Colors.grey),
            const SizedBox(width: 4),
            Text(
              DateFormat('yyyy-MM-dd HH:mm').format(order.createdAt),
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: onViewDetails,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
          ),
          child: Text(
            languageProvider.translate('view_details'),
            style: const TextStyle(
              color: Color(0xFF00D4FF),
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

// ============ GlassCard ============
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;

  const GlassCard({
    Key? key,
    required this.child,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: const ColorFilter.mode(Colors.black, BlendMode.darken),
          child: child,
        ),
      ),
    );
  }
}
