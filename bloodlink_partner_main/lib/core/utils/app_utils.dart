import 'package:flutter/material.dart';
import 'package:bloodlink_partner_1/core/constants/app_constants.dart';

class AppUtils {
  static Future<void> mockDelay([Duration? duration]) async {
    await Future.delayed(duration ?? AppConstants.mockApiDelay);
  }

  static void showSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }
}
