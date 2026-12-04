import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

class NetworkInfo {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static Timer? _pollingTimer;

  static final ValueNotifier<bool> isConnectedNotifier =
      ValueNotifier<bool>(true);
  static VoidCallback? onConnectionRestored;

  /// Check if internet is reachable via DNS lookup
  static Future<bool> hasInternet() async {
    try {
      final lookup = await InternetAddress.lookup(
        'google.com',
      ).timeout(const Duration(seconds: 3));
      if (lookup.isNotEmpty && lookup[0].rawAddress.isNotEmpty) {
        return true;
      }
    } catch (_) {}

    // Secondary fallback check to the backend host
    try {
      final fallback = await InternetAddress.lookup(
        'pbtwinsdigitech.com',
      ).timeout(const Duration(seconds: 3));
      if (fallback.isNotEmpty && fallback[0].rawAddress.isNotEmpty) {
        return true;
      }
    } catch (_) {}

    return false;
  }

  /// Start monitoring internet connectivity periodically and check immediately
  static void startMonitoring({
    Duration interval = const Duration(seconds: 5),
  }) {
    _pollingTimer?.cancel();

    // Immediate check
    checkConnectivity();

    // Periodic check
    _pollingTimer = Timer.periodic(interval, (_) {
      _periodicCheck();
    });
  }

  /// Stop monitoring
  static void stopMonitoring() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  static Future<void> _periodicCheck() async {
    final connected = await hasInternet();
    final wasConnected = isConnectedNotifier.value;
    isConnectedNotifier.value = connected;

    if (connected && !wasConnected) {
      // Just reconnected! Trigger auto sync callback
      onConnectionRestored?.call();
    }
  }

  /// Verify connection and update status (seamless offline without blocking popups)
  static Future<void> checkAndShowPopupIfNeeded() async {
    await checkConnectivity();
  }

  /// Check connection and trigger callback if restored
  static Future<void> checkConnectivity() async {
    final connected = await hasInternet();
    final wasConnected = isConnectedNotifier.value;
    isConnectedNotifier.value = connected;

    if (connected && !wasConnected) {
      onConnectionRestored?.call();
    }
  }
}
