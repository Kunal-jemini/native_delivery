import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:native_delivery/models/order_list_model.dart';
import 'package:native_delivery/providers/collect_order_provider.dart';
import 'package:native_delivery/providers/order_list_provider.dart';
import 'package:native_delivery/services/order_list_services.dart';
import 'package:native_delivery/utiils/confirm_dialog.dart';
import 'package:native_delivery/utiils/dashboard_skeleton_loading.dart';
import 'package:native_delivery/utiils/order_sync_local_storage.dart';
import 'package:native_delivery/utiils/user_local_storage.dart';
import 'package:native_delivery/widgets/bottom_nav.dart';
import 'package:native_delivery/widgets/dashboard_collect_orders.dart';
import 'package:native_delivery/widgets/dashboard_order_list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool isOrderCollected = false;
  final UserLocalStorage userLocalStorage = UserLocalStorage();

  // to show the order list data that is stored in the local storage
  final OrderSyncLocalStorage orderSyncLocalStorage = OrderSyncLocalStorage();
  List<OrderList>? orderSyncData;

  // Get the stored order list data from local storage
  Future<void> _fetchOrderData() async {
    orderSyncData = await orderSyncLocalStorage.getOrderData();
    log('Order sync data from local storage: $orderSyncData');
    setState(() {});
  }

  // to manage the order sequence
  bool isEditSequenceMode = false;
  Map<String, int> orderSequenceMap = {};

//  handle sequence inputbox change
  void onSequenceChange(String orderId, int newSequence) {
    log('orderId: $orderId sequence: $newSequence');
    setState(() {
      // Update the order sequence for the specified order Id
      orderSequenceMap = {...orderSequenceMap, orderId: newSequence};
    });
  }

  void toggleEditMode() {
    setState(() {
      isEditSequenceMode = !isEditSequenceMode;
    });
  }

  void handleSequenceUpdate() async {
    OrderListService orderListService = OrderListService();

    log('sequenceLength ${orderSequenceMap.length} ');

    if (orderSequenceMap.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please update at least one order sequence.'),
          backgroundColor: Colors.orange.shade600,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final response =
        await orderListService.updateOrderSequence(ref, orderSequenceMap);

    if (response['success'] == '1') {
      orderSequenceMap.clear();
      ref.read(orderListNotifierProvider.notifier).fetchOrderList();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order sequence updated successfully'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update sequence'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }

    toggleEditMode();

    log('sequencecData------> $orderSequenceMap');
  }

  void _onOrderCollected() async {
    // Fetch the order Collection Data
    await ref.read(collectOrderNotifierProvider.notifier).fetchCollectOrders();

    // Now calling the content section to show the screen according to the collected data
    _buildContent();
  }

  @override
  void initState() {
    super.initState();
    log('goes to init state--------->');
    ref.read(collectOrderNotifierProvider.notifier).fetchCollectOrders();
    ref.read(orderListNotifierProvider.notifier).fetchOrderList();
    _fetchOrderData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) {
            return;
          } else {
            _showExitDialog();
          }
        },
        child: _buildContent(),
      ),
      bottomNavigationBar: const BottomNav(selectedIndex: 0),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Future<void> _showExitDialog() async {
    Completer<bool> exitCompleter = Completer<bool>();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return ConfirmDialog(
          title: 'EXIT',
          message: 'Do you want to exit?',
          confirmText: "Yes",
          cancelText: "No",
          onCancel: () {
            exitCompleter.complete(false); // Complete with false if canceled
            Navigator.of(context).pop();
          },
          onConfirm: () async {
            exitCompleter.complete(true); // Complete with true if confirmed
            Navigator.of(context).pop();
          },
        );
      },
    );

    // Wait for the user's decision
    bool exitApp = await exitCompleter.future;

    if (exitApp == true) {
      if (Platform.isAndroid) {
        SystemNavigator.pop(); // For Android, closes the app
      } else if (Platform.isIOS) {
        exit(0); // For iOS, closes the app
      }
    }
  }

  // Floating button
  Widget _buildFloatingActionButton() {
    if (!isOrderCollected) {
      return const SizedBox.shrink();
    }

    return Stack(
      alignment: Alignment.bottomRight, // Align buttons to the bottom right
      children: [
        if (isEditSequenceMode) ...[
          // Cancel button
          Positioned(
            bottom: 70, // Adjust this value to position the cancel button
            child: FloatingActionButton(
              shape: const CircleBorder(),
              backgroundColor: Colors.red.shade300,
              foregroundColor: Colors.white,
              onPressed: () {
                // Handle cancel action
                toggleEditMode(); // Exit edit mode
              },
              child: const HugeIcon(
                  icon: HugeIcons.strokeRoundedCancel01, color: Colors.white),
            ),
          ),
        ],
        // Done/Edit button
        Positioned(
          bottom: 0,
          child: FloatingActionButton(
            shape: const CircleBorder(),
            backgroundColor: isEditSequenceMode ? Colors.green : Colors.black,
            foregroundColor: Colors.white,
            onPressed: () {
              // Handle done action
              if (isEditSequenceMode) {
                handleSequenceUpdate();
              } else {
                toggleEditMode();
              }
            },
            child: Icon(
              isEditSequenceMode ? Icons.done : Icons.edit,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    final collectOrderState = ref.watch(collectOrderNotifierProvider);
    final orderListState = ref.watch(orderListNotifierProvider);

    final orderData = collectOrderState.localOrders ?? collectOrderState.orders;

    // log('check is order collected-----> ${orderData?.collectionOrder}');
    setState(() {
      isOrderCollected = orderData?.collectionOrder == 1 ? true : false;
    });

    if (isOrderCollected) {
      log('goes to order Collceted');
      if (orderListState.isLoading || collectOrderState.isLoading) {
        return const DashboardSkeletonLoading();
      } else {
        return Column(
          children: [
            _buildHeader(),
            DashboardOrderList(
              isEditSequenceMode: isEditSequenceMode,
              onSequenceChange: onSequenceChange,
              orderSyncData: orderSyncData,
            ),
          ],
        );
      }
    } else {
      log('goes to not order Collceted');
      if (collectOrderState.isLoading) {
        return const DashboardSkeletonLoading();
      } else {
        return Column(
          children: [
            _buildHeader(),
            DashboardCollectOrders(onCollectOrder: _onOrderCollected),
          ],
        );
      }
    }
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 30.0),
      color: Colors.black,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _buildHeaderRow(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildLeftSection(),
        _buildRightSection(),
      ],
    );
  }

  Widget _buildLeftSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "TODAY ORDERS",
          style: TextStyle(
              color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _buildOrderSummary(),
        const SizedBox(height: 8),
        _buildDistanceInfo(),
      ],
    );
  }

  Widget _buildOrderSummary() {
    final collectOrderState = ref.watch(collectOrderNotifierProvider);
    final orderData = collectOrderState.localOrders ?? collectOrderState.orders;
    // You might want to extract order summary information from `_response`
    return RichText(
      text: TextSpan(
        children: [
          const TextSpan(
            text: "Total: ",
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          TextSpan(
            text: orderData?.todayTotalOrder.toString() ?? '0',
            style: const TextStyle(
              color: Colors.greenAccent,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const TextSpan(
            text: " / Pending: ",
            style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.w600),
          ),
          TextSpan(
            text: orderData?.todayTotalPendingOrder.toString() ?? '0',
            style: const TextStyle(
              color: Colors.redAccent,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDistanceInfo() {
    return Row(
      children: [
        const Icon(
          Icons.location_on,
          color: Colors.white70,
          size: 20,
        ),
        const SizedBox(width: 3),
        RichText(
          text: TextSpan(
            children: [
              const TextSpan(
                text: "0",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const TextSpan(
                text: " km ",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              TextSpan(
                text: "Total Distance",
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRightSection() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildCircularProgress(),
        ],
      ),
    );
  }

  Widget _buildCircularProgress() {
    final collectOrderState = ref.watch(collectOrderNotifierProvider);
    final orderData = collectOrderState.localOrders ?? collectOrderState.orders;

    // Ensure that the data is cast to int, and handle null values properly
    int totalOrder =
        int.tryParse(orderData?.todayTotalOrder?.toString() ?? '0') ?? 0;
    int pendingOrder =
        int.tryParse(orderData?.todayTotalPendingOrder?.toString() ?? '0') ?? 0;

    // Calculate delivery performance (0% if all pending, 100% if no pending)
    double percentValue = totalOrder > 0
        ? (1 - (pendingOrder / totalOrder)) // Normalize percent to 0.0-1.0
        : 0;

    String percentText =
        (percentValue * 100).toStringAsFixed(1); // Format as percentage text

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          height: 90,
          width: 90,
          child: CircularProgressIndicator(
            value: percentValue, // Now this is between 0.0 and 1.0
            strokeWidth: 3,
            backgroundColor: Colors.grey[800],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
          ),
        ),
        _buildCircularProgressText(percentText), // Display percentage as text
      ],
    );
  }

  Widget _buildCircularProgressText(String percent) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "$percent%", // Show percentage as text
          style: const TextStyle(
            color: Colors.greenAccent,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          "Delivery\nPerformance",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 8,
          ),
        ),
      ],
    );
  }
}
