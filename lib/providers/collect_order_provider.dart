import 'dart:developer';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:native_delivery/models/collect_order_model.dart';
import 'package:native_delivery/services/collect_order_service.dart';
import 'package:native_delivery/utiils/dashboard_local_storage.dart';

// State Class
class CollectOrderState {
  final CollectOrderResponse? orders; // API fetched orders
  final CollectOrderResponse? localOrders; // Local storage orders
  final bool isLoading;
  final String? error;

  CollectOrderState({
    this.orders,
    this.localOrders,
    this.isLoading = false,
    this.error,
  });

  CollectOrderState copyWith({
    CollectOrderResponse? orders,
    CollectOrderResponse? localOrders,
    bool? isLoading,
    String? error,
  }) {
    return CollectOrderState(
      orders: orders ?? this.orders,
      localOrders: localOrders ?? this.localOrders,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

// Notifier for managing orders
class CollectOrderNotifier extends StateNotifier<CollectOrderState> {
  CollectOrderNotifier() : super(CollectOrderState(isLoading: true)) {
    _initialize();
  }

  Future<void> _initialize() async {
    await loadOrdersFromLocalStorage();
  }

  Future<void> loadOrdersFromLocalStorage() async {
    final dashboardLocalStorage = DashboardLocalStorage();
    CollectOrderResponse? collectOrderData =
        await dashboardLocalStorage.getCollectOrderData();

    if (collectOrderData != null) {
      // Convert local JSON string to CollectOrderResponse object
      final localOrders = collectOrderData;
      state = state.copyWith(localOrders: localOrders);
    } else {
      // Handle the case where there is no local data
      state = state.copyWith(localOrders: null);
    }
  }

  Future<void> fetchCollectOrders() async {
    final collectOrderService = CollectOrderService();
    try {
      final response = await collectOrderService.collectOrders();
      if (response.statusCode == 200) {
        final orders =
            CollectOrderResponse.fromJson(json.decode(response.body));

        // Store the fetched data in local storage
        await DashboardLocalStorage().storeCollectOrderData(orders);

        state = state.copyWith(
            orders: orders, localOrders: orders, isLoading: false, error: null);
      } else {
        state =
            state.copyWith(isLoading: false, error: 'Failed to load orders');
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

// Provider for accessing the notifier
final collectOrderNotifierProvider =
    StateNotifierProvider<CollectOrderNotifier, CollectOrderState>(
  (ref) => CollectOrderNotifier(),
);
