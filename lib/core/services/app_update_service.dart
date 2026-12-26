import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

import '../constants/app_colors.dart';
import '../network/network_info.dart';

/// Enforces compulsory Google Play Store updates using Android's
/// Play Core Immediate In-App Update flow.
class AppUpdateService {
  AppUpdateService._();

  static bool _isChecking = false;
  static bool _isDialogShowing = false;

  /// Checks Google Play for an available update and forces the user to update
  /// before continuing to use the app.
  static Future<void> checkForMandatoryUpdate() async {
    if (kIsWeb || !Platform.isAndroid) return;
    if (_isChecking || _isDialogShowing) return;

    _isChecking = true;
    try {
      final info = await InAppUpdate.checkForUpdate();

      if (info.updateAvailability ==
              UpdateAvailability.developerTriggeredUpdateInProgress &&
          info.immediateUpdateAllowed) {
        final result = await InAppUpdate.performImmediateUpdate();
        if (result != AppUpdateResult.success) {
          _showMandatoryUpdateDialog();
        }
        return;
      }

      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        if (info.immediateUpdateAllowed) {
          final result = await InAppUpdate.performImmediateUpdate();
          if (result != AppUpdateResult.success) {
            _showMandatoryUpdateDialog();
          }
        } else if (info.flexibleUpdateAllowed) {
          final result = await InAppUpdate.startFlexibleUpdate();
          if (result == AppUpdateResult.success) {
            await InAppUpdate.completeFlexibleUpdate();
          } else {
            _showMandatoryUpdateDialog();
          }
        } else {
          _showMandatoryUpdateDialog();
        }
      }
    } catch (_) {
      // Ignored on debug/sideloaded builds (not installed from Play Store)
      // or when offline.
    } finally {
      _isChecking = false;
    }
  }

  static void _showMandatoryUpdateDialog() {
    if (_isDialogShowing) return;
    final context = NetworkInfo.navigatorKey.currentContext;
    if (context == null) return;

    _isDialogShowing = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(
                Icons.system_update_rounded,
                color: AppColors.primary,
                size: 26,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Update Required',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: const Text(
            'A new version of Kuppaiyilla Kovai is available on Google Play Store. Please update the app to continue.',
            style: TextStyle(fontSize: 14, height: 1.4),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  _isDialogShowing = false;
                  await checkForMandatoryUpdate();
                },
                icon: const Icon(Icons.download_rounded, size: 20),
                label: const Text(
                  'Update Now',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      _isDialogShowing = false;
    });
  }
}
