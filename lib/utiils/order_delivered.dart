import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:native_delivery/models/order_list_model.dart';
import 'package:native_delivery/providers/order_list_provider.dart';
import 'package:native_delivery/screens/dashboard_screen.dart';
import 'package:native_delivery/services/order_delivered_service.dart';
import 'package:native_delivery/utiils/check_internet_connection.dart';
import 'package:native_delivery/utiils/loading.dart';
import 'package:native_delivery/utiils/order_sync_local_storage.dart';

class OrderDelivered {
  final OrderDeliveredService orderDeliveredService = OrderDeliveredService();
  final OrderSyncLocalStorage orderSyncLocalStorage = OrderSyncLocalStorage();
  List<OrderList>? orderSyncData;

  Future<void> submitOrderDelivery(BuildContext context, List<OrderList> order,
      String imagePath, WidgetRef ref, String? additionalRemarkStatus) async {
    try {
      bool hasInternet = await isConnectedToInternet();
      if (!context.mounted) return;

      if (!hasInternet) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Check your internet connection.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      orderSyncData = await orderSyncLocalStorage.getOrderData();

      if (!context.mounted) return;
      Loading.show(context);

      // Call the submitOrderDelivery method from OrderDeliveredService
      final response = await orderDeliveredService.submitOrderDelivery(
          context, order, imagePath, '', additionalRemarkStatus);

      if (!context.mounted) return;
      Loading.hide(context);

      log('Response Data: $response');

      if (response['success'] == '1') {
        // Display success message
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order delivered successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        orderSyncData?.remove(order);

        // Refresh the order list state
        ref.read(orderListNotifierProvider.notifier).fetchOrderList();

        // Navigate to the DashboardScreen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DashboardScreen()),
        );
      } else {
        // Handle the error response from the server
        log('Error submitting order: ${response['text']}');
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting order: ${response['text']}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (error) {
      // Hide loading indicator if an error occurs
      Loading.hide(context);

      // Log and show error message
      log('Error submitting order: $error');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error submitting order: $error'),
          backgroundColor: Colors.red,
        ),
      );

      // Navigate to the DashboardScreen in case of an error
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => DashboardScreen()),
      );
    }
  }
}
