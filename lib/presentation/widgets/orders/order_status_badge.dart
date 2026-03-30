// lib/presentation/widgets/orders/order_status_badge.dart
import 'package:flutter/material.dart';

class OrderStatusBadge extends StatelessWidget {
  final String status;
  final bool showIcon;
  final double size;

  const OrderStatusBadge({
    Key? key,
    required this.status,
    this.showIcon = true,
    this.size = 12,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final statusInfo = _getStatusInfo(status);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: statusInfo.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: statusInfo.color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(
              statusInfo.icon,
              color: statusInfo.color,
              size: size,
            ),
            const SizedBox(width: 4),
          ],
          Text(
            statusInfo.text,
            style: TextStyle(
              fontSize: size,
              fontWeight: FontWeight.bold,
              color: statusInfo.color,
            ),
          ),
        ],
      ),
    );
  }

  StatusInfo _getStatusInfo(String status) {
    switch (status) {
      case 'pending':
        return StatusInfo(
          text: 'معلق',
          color: Colors.orange,
          icon: Icons.pending,
        );
      case 'approved':
        return StatusInfo(
          text: 'مقبول',
          color: Colors.blue,
          icon: Icons.thumb_up,
        );
      case 'waiting_payment':
        return StatusInfo(
          text: 'بانتظار الدفع',
          color: Colors.amber,
          icon: Icons.payment,
        );
      case 'processing':
        return StatusInfo(
          text: 'قيد المعالجة',
          color: Colors.blue,
          icon: Icons.settings,
        );
      case 'ready_for_delivery':
        return StatusInfo(
          text: 'جاهز للتوصيل',
          color: Colors.green,
          icon: Icons.local_shipping,
        );
      case 'assigned_to_driver':
        return StatusInfo(
          text: 'مخصص للسائق',
          color: Colors.purple,
          icon: Icons.person,
        );
      case 'picked_up':
        return StatusInfo(
          text: 'تم الاستلام',
          color: Colors.indigo,
          icon: Icons.inventory_2,
        );
      case 'in_transit':
        return StatusInfo(
          text: 'قيد التوصيل',
          color: Colors.deepPurple,
          icon: Icons.directions_car,
        );
      case 'delivered':
        return StatusInfo(
          text: 'تم التسليم',
          color: Colors.green,
          icon: Icons.check_circle,
        );
      case 'completed':
        return StatusInfo(
          text: 'مكتمل',
          color: Colors.green,
          icon: Icons.done_all,
        );
      case 'cancelled':
        return StatusInfo(
          text: 'ملغي',
          color: Colors.red,
          icon: Icons.cancel,
        );
      default:
        return StatusInfo(
          text: status,
          color: Colors.grey,
          icon: Icons.help_outline,
        );
    }
  }
}

class StatusInfo {
  final String text;
  final Color color;
  final IconData icon;

  StatusInfo({
    required this.text,
    required this.color,
    required this.icon,
  });
}

// نسخة مصغرة للشارة
class CompactStatusBadge extends StatelessWidget {
  final String status;

  const CompactStatusBadge({
    Key? key,
    required this.status,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final statusInfo = _getStatusInfo(status);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: statusInfo.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: statusInfo.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            statusInfo.text,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: statusInfo.color,
            ),
          ),
        ],
      ),
    );
  }

  StatusInfo _getStatusInfo(String status) {
    // نفس الدالة السابقة
    return OrderStatusBadge(status: status)._getStatusInfo(status);
  }
}