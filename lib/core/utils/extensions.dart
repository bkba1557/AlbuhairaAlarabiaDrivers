// lib/core/utils/extensions.dart
import 'package:delivery_app/core/utils/helpers.dart';
import 'package:flutter/material.dart';

extension StringExtensions on String {
  String get capitalizeFirst {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  String get toArabicNumbers {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

    String result = this;
    for (int i = 0; i < english.length; i++) {
      result = result.replaceAll(english[i], arabic[i]);
    }
    return result;
  }
}

extension DateTimeExtensions on DateTime {
  String get formattedDate {
    return Helpers.formatDate(this);
  }

  String get formattedTime {
    return Helpers.formatTime(this);
  }

  String get formattedDateTime {
    return Helpers.formatDateTime(this);
  }

  String get timeAgo {
    return Helpers.getTimeAgo(this);
  }

  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && month == yesterday.month && day == yesterday.day;
  }
}

extension DoubleExtensions on double {
  String get toCurrency {
    return Helpers.formatCurrency(this);
  }

  String get toDistance {
    if (this < 1) {
      return '${(this * 1000).toStringAsFixed(0)} م';
    } else {
      return '${toStringAsFixed(1)} كم';
    }
  }
}

extension ContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  double get width => MediaQuery.of(this).size.width;
  double get height => MediaQuery.of(this).size.height;
}