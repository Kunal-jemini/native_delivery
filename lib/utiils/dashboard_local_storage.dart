import 'dart:convert';
import 'dart:developer';

import 'package:native_delivery/models/collect_order_model.dart';
import 'package:native_delivery/models/order_list_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardLocalStorage {
  // For storing the collection data
  Future<void> storeCollectOrderData(
      CollectOrderResponse? collectOrderResponse) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      // Convert CollectOrderResponse object to a json string
      if (collectOrderResponse != null) {
        String collectOrderString = jsonEncode(collectOrderResponse.toJson());

        // log('entered in set localstorage data collectOrder-----> $collectOrderString');
        await prefs.setString('collectOrderData', collectOrderString);
      } else {
        log('CollectOrderResponse is null');
      }
    } catch (err) {
      log('Error in storeCollectOrderData--->  $err');
    }
  }

  // To get the collect order data from local storage
  Future<CollectOrderResponse?> getCollectOrderData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? collectOrderString = prefs.getString('collectOrderData');

    if (collectOrderString != null) {
      Map<String, dynamic> collectOrderData = jsonDecode(collectOrderString);
      return CollectOrderResponse.fromJson(collectOrderData);
    }
    return null;
  }

  // For storing the order list data
  Future<void> storeOrderListData(OrderListResponse? orderListResponse) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      // Convert CollectOrderResponse object to a json string
      if (orderListResponse != null) {
        String orderListString = jsonEncode(orderListResponse.toJson());

        // log('entered in set localstorage data storeOrderListData-----> $orderListString');
        await prefs.setString('orderListData', orderListString);
      } else {
        log('orderListResponse is null');
      }
    } catch (err) {
      log('Error in storeOrderListData--->  $err');
    }
  }

  // For getting the order list data from localstorage
  Future<OrderListResponse?> getOrderListData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? orderListString = prefs.getString('orderListData');

    if (orderListString != null) {
      Map<String, dynamic> orderListData = jsonDecode(orderListString);
      return OrderListResponse.fromJson(orderListData);
    }
    return null;
  }

  Future<void> clearDashboardData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('orderListata');
    prefs.remove('collectOrderData');
  }
}
