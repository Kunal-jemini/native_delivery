import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:native_delivery/providers/admin_dashboard_provider.dart';
import 'package:native_delivery/providers/collect_order_provider.dart';
import 'package:native_delivery/providers/order_list_provider.dart';
import 'package:native_delivery/screens/login_screen.dart';
import 'package:native_delivery/utiils/dashboard_local_storage.dart';
import 'package:native_delivery/utiils/order_sync_local_storage.dart';
import 'package:native_delivery/utiils/user_local_storage.dart';

Future<void> logoutSuperVisor(BuildContext context, WidgetRef ref) async {
  log('User logged out');

  // Clear local storage
  final UserLocalStorage userLocalStorage = UserLocalStorage();
  final OrderSyncLocalStorage orderSyncLocalStorage = OrderSyncLocalStorage();
  final DashboardLocalStorage dashboardLocalStorage = DashboardLocalStorage();

  try {
    await userLocalStorage.clearUserData();
    await orderSyncLocalStorage.clearOrderData();
    await dashboardLocalStorage.clearDashboardData();

    // Clear and reset Riverpod states
    ref.invalidate(collectOrderNotifierProvider);
    ref.invalidate(orderListNotifierProvider);
    ref.invalidate(adminDashboardNotifierProvider);

    // Show a success message
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logged out successfully')),
    );
  } catch (e) {
    log('Error clearing local storage: $e');
    // Optionally show an error message to the user
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Error logging out. Please try again.')),
    );
    return; // Exit the function if there was an error
  }

  // Navigate to login screen
  if (!context.mounted) return;
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (context) => const LoginScreen()),
    (route) => false,
  );
}
