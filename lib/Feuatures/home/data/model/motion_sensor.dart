// lib/models/motion_sensor.dart
import 'package:flutter/material.dart'; // لـ IconData
import 'dart:math';

class MotionSensor {
  final double x;
  final double y;
  final double z;
  final DateTime timestamp;

  MotionSensor({
    required this.x,
    required this.y,
    required this.z,
    required this.timestamp,
  });

  String get bodyPosition {
    final absX = x.abs();
    final absY = y.abs();
    final absZ = z.abs();

    const double uprightThreshold = 0.75; // Adjust based on calibration
    const double horizontalThreshold = 0.25; // Adjust based on calibration

    if (absZ > uprightThreshold && absX < horizontalThreshold && absY < horizontalThreshold) {
      return 'جالس/قائم';
    } else if ((absX > uprightThreshold || absY > uprightThreshold) && absZ < horizontalThreshold) {
      // Handles lying on X or Y axis predominantly with Z near zero
      return 'نائم/أفقي';
    }
    return 'وضع غير محدد';
  }

  // **جديد: getters للون والأيقونة بناءً على الوضع**
  Color get positionColor {
    switch (bodyPosition) {
      case 'جالس/قائم':
        return Colors.blue.shade700;
      case 'نائم/أفقي':
        return Colors.deepOrange.shade700;
      default:
        return Colors.grey.shade600;
    }
  }

  IconData get positionIcon {
    switch (bodyPosition) {
      case 'جالس/قائم':
        return Icons.accessibility_new; // أو أيقونة شخص جالس
      case 'نائم/أفقي':
        return Icons.airline_seat_legroom_extra; // أو أيقونة شخص نائم
      default:
        return Icons.help_outline;
    }
  }

  String get bodyTiltAngles {
    double pitch = atan2(x, sqrt(y * y + z * z)) * 180 / pi;
    double roll = atan2(y, sqrt(x * x + z * z)) * 180 / pi;
    return 'ميلان: Pitch=${pitch.toStringAsFixed(1)}°, Roll=${roll.toStringAsFixed(1)}°';
  }
}