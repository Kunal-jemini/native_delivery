import 'dart:convert';
import 'dart:developer';
import 'package:native_delivery/models/order_list_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrderSyncLocalStorage {
  // Store multiple OrderList objects
  Future<void> storeOrderData(List<OrderList> newOrder, String imagePath,
      String additionalRemarkStatus) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      // Retrieve existing order data from SharedPreferences
      String? existingOrderString = prefs.getString('order_data');

      // Convert existing order data to List<Map<String, dynamic>> if available
      List<Map<String, dynamic>> orderDataList = [];
      if (existingOrderString != null) {
        List<dynamic> existingOrders = jsonDecode(existingOrderString);
        orderDataList = List<Map<String, dynamic>>.from(existingOrders);
      }

      // Iterate over the newOrder list and convert each OrderList object to JSON
      for (var order in newOrder) {
        Map<String, dynamic> newOrderData = order.toJson();
        newOrderData['image_path'] = imagePath;
        newOrderData['additional_remark_status'] =
            additionalRemarkStatus; // Add the image path to each order data
        orderDataList.add(newOrderData);
      }

      // Convert the updated order data list back to JSON
      String orderString = jsonEncode(orderDataList);

      // Store the updated order data back in SharedPreferences
      await prefs.setString('order_data', orderString);
    } catch (err) {
      log('Error in storing orders data: $err');
    }
  }

  // Get multiple OrderList objects
  Future<List<OrderList>?> getOrderData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? orderString = prefs.getString('order_data');

      if (orderString != null) {
        List<dynamic> orderDataList = jsonDecode(orderString);
        return orderDataList
            .map((orderData) => OrderList.fromJson(orderData))
            .toList();
      }
      return null;
    } catch (err) {
      log('Error in getting order data: $err');
      return null;
    }
  }

  // Clear all stored orders
  Future<void> clearOrderData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('order_data');
  }
}
