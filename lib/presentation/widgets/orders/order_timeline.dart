import 'package:flutter/material.dart';
import 'package:delivery_app/data/models/assigned_order_model.dart';

class OrderTimeline extends StatelessWidget {
  final List<OrderTracking> tracking;
  final String currentStatus;
  final Color primaryColor;

  const OrderTimeline({
    Key? key,
    required this.tracking,
    required this.currentStatus,
    this.primaryColor = Colors.blue, // اللون الافتراضي
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final timelineSteps = _generateTimelineSteps();
    final themePrimaryColor = Theme.of(context).primaryColor;
    final actualPrimaryColor = primaryColor != Colors.blue ? primaryColor : themePrimaryColor;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // العنوان
          _buildHeader(actualPrimaryColor),
          const SizedBox(height: 16),
          
          // الخط الزمني
          _buildTimeline(timelineSteps, actualPrimaryColor),
        ],
      ),
    );
  }

  Widget _buildHeader(Color primaryColor) {
    return Row(
      children: [
        Icon(
          Icons.timeline,
          color: primaryColor,
          size: 20,
        ),
        const SizedBox(width: 8),
        Text(
          'مسار الطلب',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeline(List<TimelineStep> steps, Color primaryColor) {
    return Column(
      children: steps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        final isLast = index == steps.length - 1;

        return _buildTimelineItem(
          step: step,
          isLast: isLast,
          isActive: step.isCompleted || step.isCurrent,
          primaryColor: primaryColor,
        );
      }).toList(),
    );
  }

  Widget _buildTimelineItem({
    required TimelineStep step,
    required bool isLast,
    required bool isActive,
    required Color primaryColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // الخط والعلامة
        _buildTimelineIndicator(
          isLast: isLast, 
          isActive: isActive, 
          primaryColor: primaryColor
        ),
        const SizedBox(width: 12),
        
        // المحتوى
        Expanded(
          child: _buildTimelineContent(step, isActive, primaryColor),
        ),
      ],
    );
  }

  Widget _buildTimelineIndicator({
    required bool isLast,
    required bool isActive,
    required Color primaryColor,
  }) {
    return Column(
      children: [
        // العلامة
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: isActive ? primaryColor : Colors.grey[300],
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive ? primaryColor : Colors.grey[400]!,
              width: 2,
            ),
          ),
          child: isActive
              ? const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 12,
                )
              : null,
        ),
        // الخط
        if (!isLast)
          Container(
            width: 2,
            height: 40,
            color: isActive ? primaryColor : Colors.grey[300],
            margin: const EdgeInsets.symmetric(vertical: 4),
          ),
      ],
    );
  }

  Widget _buildTimelineContent(TimelineStep step, bool isActive, Color primaryColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            step.title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              color: isActive ? Colors.grey[800] : Colors.grey[600],
            ),
          ),
          if (step.subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              step.subtitle!,
              style: TextStyle(
                fontSize: 12,
                color: isActive ? primaryColor : Colors.grey[600],
              ),
            ),
          ],
          if (step.description != null) ...[
            const SizedBox(height: 4),
            Text(
              step.description!,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
              ),
            ),
          ],
          if (step.time != null) ...[
            const SizedBox(height: 2),
            Text(
              step.time!,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[400],
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<TimelineStep> _generateTimelineSteps() {
    final steps = <TimelineStep>[];
    
    // الحالة الافتراضية - الطلب مبدئي
    steps.add(TimelineStep(
      title: 'تم إنشاء الطلب',
      isCompleted: true,
      isCurrent: false,
      time: tracking.isNotEmpty ? _formatTime(tracking.first.timestamp) : null,
    ));

    // تتبع الحالات من التتبع
    for (final track in tracking) {
      steps.add(TimelineStep(
        title: _getTrackingTitle(track.status),
        subtitle: track.note,
        description: track.location?.address,
        isCompleted: _isStatusCompleted(track.status),
        isCurrent: track.status == currentStatus,
        time: _formatTime(track.timestamp),
      ));
    }

    // إذا كانت الحالة الحالية لم يتم تتبعها بعد
    if (!steps.any((step) => step.isCurrent)) {
      steps.add(TimelineStep(
        title: _getTrackingTitle(currentStatus),
        isCompleted: _isStatusCompleted(currentStatus),
        isCurrent: true,
      ));
    }

    return steps;
  }

  String _getTrackingTitle(String status) {
    switch (status) {
      case 'pending':
        return 'تم استلام الطلب';
      case 'approved':
        return 'تمت الموافقة';
      case 'waiting_payment':
        return 'بانتظار الدفع';
      case 'processing':
        return 'جاري التحضير';
      case 'ready_for_delivery':
        return 'جاهز للتوصيل';
      case 'assigned_to_driver':
        return 'مخصص للسائق';
      case 'picked_up':
        return 'تم الاستلام';
      case 'in_transit':
        return 'قيد التوصيل';
      case 'delivered':
        return 'تم التسليم';
      case 'completed':
        return 'مكتمل';
      case 'cancelled':
        return 'ملغي';
      default:
        return status;
    }
  }

  bool _isStatusCompleted(String status) {
    final completedStatuses = [
      'approved',
      'processing', 
      'ready_for_delivery',
      'assigned_to_driver',
      'picked_up',
      'in_transit',
      'delivered',
      'completed'
    ];
    
    return completedStatuses.contains(status);
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inDays > 0) {
      return 'منذ ${difference.inDays} يوم';
    } else if (difference.inHours > 0) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inMinutes > 0) {
      return 'منذ ${difference.inMinutes} دقيقة';
    }
    return 'الآن';
  }
}

class TimelineStep {
  final String title;
  final String? subtitle;
  final String? description;
  final String? time;
  final bool isCompleted;
  final bool isCurrent;

  TimelineStep({
    required this.title,
    this.subtitle,
    this.description,
    this.time,
    required this.isCompleted,
    required this.isCurrent,
  });
}

// نسخة مبسطة للخط الزمني
class CompactTimeline extends StatelessWidget {
  final String currentStatus;
  final Color primaryColor;

  const CompactTimeline({
    Key? key,
    required this.currentStatus,
    this.primaryColor = Colors.blue,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final steps = _generateCompactSteps();
    final themePrimaryColor = Theme.of(context).primaryColor;
    final actualPrimaryColor = primaryColor != Colors.blue ? primaryColor : themePrimaryColor;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[50],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: steps.map((step) {
          return _buildCompactStep(step, actualPrimaryColor);
        }).toList(),
      ),
    );
  }

  Widget _buildCompactStep(CompactTimelineStep step, Color primaryColor) {
    return Column(
      children: [
        // النقطة
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: step.isActive ? primaryColor : Colors.grey[300],
            shape: BoxShape.circle,
          ),
          child: step.isCompleted
              ? const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 14,
                )
              : null,
        ),
        const SizedBox(height: 4),
        // النص
        Text(
          step.title,
          style: TextStyle(
            fontSize: 10,
            color: step.isActive ? primaryColor : Colors.grey[600],
            fontWeight: step.isActive ? FontWeight.bold : FontWeight.normal,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
        ),
      ],
    );
  }

  List<CompactTimelineStep> _generateCompactSteps() {
    return [
      CompactTimelineStep(
        title: 'مقبول',
        isCompleted: _isStatusCompleted('approved'),
        isActive: currentStatus == 'approved',
      ),
      CompactTimelineStep(
        title: 'جاهز',
        isCompleted: _isStatusCompleted('ready_for_delivery'),
        isActive: currentStatus == 'ready_for_delivery',
      ),
      CompactTimelineStep(
        title: 'مستلم',
        isCompleted: _isStatusCompleted('picked_up'),
        isActive: currentStatus == 'picked_up',
      ),
      CompactTimelineStep(
        title: 'في الطريق',
        isCompleted: _isStatusCompleted('in_transit'),
        isActive: currentStatus == 'in_transit',
      ),
      CompactTimelineStep(
        title: 'تم التسليم',
        isCompleted: _isStatusCompleted('delivered'),
        isActive: currentStatus == 'delivered',
      ),
    ];
  }

  bool _isStatusCompleted(String status) {
    final statusOrder = [
      'pending',
      'approved',
      'ready_for_delivery',
      'picked_up',
      'in_transit',
      'delivered',
      'completed'
    ];
    
    final currentIndex = statusOrder.indexOf(currentStatus);
    final targetIndex = statusOrder.indexOf(status);
    
    return currentIndex >= targetIndex && targetIndex != -1;
  }
}

class CompactTimelineStep {
  final String title;
  final bool isCompleted;
  final bool isActive;

  CompactTimelineStep({
    required this.title,
    required this.isCompleted,
    required this.isActive,
  });
}