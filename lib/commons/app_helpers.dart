import 'dart:ui';

import 'package:flutter/material.dart';

class AppHelper {
  static String formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year} '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }

  static Color statusBg(int status) {
    switch (status) {
      case 4:
        return Colors.green.shade100;
      case 2:
        return Colors.orange.shade100;
      default:
        return Colors.grey.shade300;
    }
  }

  static Color statusTextColor(int status) {
    switch (status) {
      case 1:
        return Colors.green.shade800;
      case 2:
        return Colors.orange.shade800;
      case 3:
        return Colors.red.shade800;
      default:
        return Colors.grey.shade800;
    }
  }

  static String statusText(int status) {
    switch (status) {
      case 1:
        return 'Success';
      case 2:
        return 'Partial';
      case 3:
        return 'Failed';
      default:
        return 'Unknown';
    }
  }
}
