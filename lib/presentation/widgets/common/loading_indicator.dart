// lib/presentation/widgets/common/loading_indicator.dart
// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:delivery_app/core/theme/colors.dart';
import 'package:delivery_app/core/theme/text_styles.dart';
import 'package:flutter/material.dart';

class LoadingIndicator extends StatelessWidget {
  final String? message;
  final double size;
  final Color color;

  const LoadingIndicator({
    Key? key,
    this.message,
    this.size = 40,
    this.color = AppColors.primary,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: TextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

// مؤشر تحميل مع خلفية
class LoadingOverlay extends StatelessWidget {
  final String? message;
  final bool withBackground;

  const LoadingOverlay({
    Key? key,
    this.message,
    this.withBackground = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: withBackground ? Colors.black.withOpacity(0.5) : Colors.transparent,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: withBackground ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: withBackground
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
          child:  Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LoadingIndicator(size: 32),
              if (message != null) ...[
                SizedBox(height: 16),
                Text(
                  message!,
                  style: TextStyles.bodyMedium,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// مؤشر تحميل للقوائم
class ListLoadingIndicator extends StatelessWidget {
  final bool hasMore;
  final VoidCallback? onLoadMore;

  const ListLoadingIndicator({
    Key? key,
    this.hasMore = true,
    this.onLoadMore,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!hasMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'لا توجد المزيد من العناصر',
          textAlign: TextAlign.center,
          style: TextStyles.bodyMedium,
        ),
      );
    }

    return Padding(
      padding:   EdgeInsets.all(16),
      child: GestureDetector(
        onTap: onLoadMore,
        child:   Column(
          children: [
            LoadingIndicator(size: 24),
            SizedBox(height: 8),
            Text(
              'جاري تحميل المزيد...',
              style: TextStyles.caption,
            ),
          ],
        ),
      ),
    );
  }
}

// مؤشر تحميل للزر
class ButtonLoadingIndicator extends StatelessWidget {
  final Color color;

  const ButtonLoadingIndicator({
    Key? key,
    this.color = Colors.white,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}