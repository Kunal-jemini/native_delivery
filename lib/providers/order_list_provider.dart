import 'dart:developer';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'package:native_delivery/models/order_list_model.dart';
import 'package:native_delivery/services/order_list_services.dart';
import 'package:native_delivery/utiils/dashboard_local_storage.dart';

// Static Class
class OrderListState {
  final OrderListResponse? orderList;
  final OrderListResponse? localOrderList;
  final bool isLoading;
  final String? error;

  OrderListState({
    this.orderList,
    this.localOrderList,
    this.isLoading = false,
    this.error,
  });

  OrderListState copyWith({
    OrderListResponse? orderList,
    OrderListResponse? localOrderList,
    bool? isLoading,
    String? error,
  }) {
    return OrderListState(
      orderList: orderList ?? this.orderList,
      localOrderList: localOrderList ?? this.localOrderList,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

// Notifier for managin the order lists
class OrderListNotifier extends StateNotifier<OrderListState> {
  OrderListNotifier() : super(OrderListState(isLoading: true)) {
    _initialize();
  }

  Future<void> _initialize() async {
    await loadOrderListFromLocalStorage();
  }

  Future<void> loadOrderListFromLocalStorage() async {
    final dashboardLocalStorage = DashboardLocalStorage();
    // Assuming getOrderListData() returns a JSON string
    OrderListResponse? orderListData =
        await dashboardLocalStorage.getOrderListData();

    if (orderListData != null) {
      // Convert local JSON string to CollectOrderResponse object
      final localOrderList = orderListData;
      state = state.copyWith(localOrderList: localOrderList);
    } else {
      // Handle the case where there is no local data
      state = state.copyWith(localOrderList: null);
    }
  }

  Future<void> fetchOrderList() async {
    final orderListService = OrderListService();

    try {
      final response = await orderListService.fetchOrders();

      if (response.statusCode == 200) {
        final orderlist =
            OrderListResponse.fromJson(json.decode(response.body));
        // state =
        //     state.copyWith(orderList: orderlist, isLoading: false, error: null);

        // Store the fetched data in local storage
        await DashboardLocalStorage().storeOrderListData(orderlist);
        state = state.copyWith(
            orderList: orderlist,
            localOrderList: orderlist,
            isLoading: false,
            error: null);
      } else {
        state = state.copyWith(
            isLoading: false, error: 'Failed to fetch order list');
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

// provider for accessing the notifier
final orderListNotifierProvider =
    StateNotifierProvider<OrderListNotifier, OrderListState>(
  (ref) => OrderListNotifier(),
);
