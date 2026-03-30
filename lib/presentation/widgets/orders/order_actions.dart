// lib/presentation/widgets/orders/order_actions.dart
import 'package:delivery_app/core/theme/colors.dart';
import 'package:delivery_app/core/theme/text_styles.dart';
import 'package:flutter/material.dart';

class OrderActions extends StatelessWidget {
  final String orderId;
  final String currentStatus;
  final bool isAvailableOrder;
  final VoidCallback? onAccept;
  final VoidCallback? onStartDelivery;
  final VoidCallback? onCompleteDelivery;
  final VoidCallback? onViewDetails;
  final VoidCallback? onChat;

  const OrderActions({
    Key? key,
    required this.orderId,
    required this.currentStatus,
    this.isAvailableOrder = false,
    this.onAccept,
    this.onStartDelivery,
    this.onCompleteDelivery,
    this.onViewDetails,
    this.onChat,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // أزرار الإجراءات حسب الحالة
        _buildActionButtons(context),
        const SizedBox(height: 8),
        
        // أزرار إضافية
        _buildAdditionalButtons(),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    if (isAvailableOrder) {
      return _buildAvailableOrderActions();
    }

    switch (currentStatus) {
      case 'assigned_to_driver':
        return _buildAssignedActions();
      case 'picked_up':
        return _buildPickedUpActions();
      case 'in_transit':
        return _buildInTransitActions();
      case 'ready_for_delivery':
        return _buildReadyForDeliveryActions();
      default:
        return _buildDefaultActions();
    }
  }

  Widget _buildAvailableOrderActions() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onAccept,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.success,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, size: 20),
            const SizedBox(width: 8),
            Text(
              'قبول الطلب',
              style: TextStyles.button,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssignedActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onViewDetails,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('عرض التفاصيل'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton(
            onPressed: onStartDelivery,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('بدء التوصيل'),
          ),
        ),
      ],
    );
  }

  Widget _buildPickedUpActions() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onStartDelivery,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.directions_car, size: 20),
            const SizedBox(width: 8),
            Text(
              'بدء التوصيل',
              style: TextStyles.button,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInTransitActions() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onCompleteDelivery,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.success,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.done_all, size: 20),
            const SizedBox(width: 8),
            Text(
              'تأكيد التسليم',
              style: TextStyles.button,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReadyForDeliveryActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onViewDetails,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: const Text('التفاصيل'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: onAccept,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: const Text('قبول الطلب'),
          ),
        ),
      ],
    );
  }

  Widget _buildDefaultActions() {
    return Row(
      children: [
        if (onViewDetails != null) ...[
          Expanded(
            child: OutlinedButton(
              onPressed: onViewDetails,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('التفاصيل'),
            ),
          ),
          const SizedBox(width: 8),
        ],
        if (onChat != null) ...[
          Expanded(
            child: OutlinedButton(
              onPressed: onChat,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.secondary,
                side: const BorderSide(color: AppColors.secondary),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat, size: 16),
                  SizedBox(width: 4),
                  Text('محادثة'),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAdditionalButtons() {
    return Row(
      children: [
        if (onChat != null && !isAvailableOrder) ...[
          Expanded(
            child: TextButton(
              onPressed: onChat,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.chat_bubble_outline, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'التواصل مع العميل',
                    style: TextStyles.caption.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (onViewDetails != null && !isAvailableOrder) ...[
          Expanded(
            child: TextButton(
              onPressed: onViewDetails,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.info_outline, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'تفاصيل الطلب',
                    style: TextStyles.caption.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}