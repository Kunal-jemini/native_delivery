import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:native_delivery/models/order_list_model.dart';
import 'package:native_delivery/providers/order_list_provider.dart';
import 'package:native_delivery/widgets/dashboard_horizontal_card.dart';
import 'package:native_delivery/widgets/order_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardOrderList extends ConsumerStatefulWidget {
  const DashboardOrderList({
    Key? key,
    required this.isEditSequenceMode,
    required this.onSequenceChange,
    required this.orderSyncData,
  }) : super(key: key);

  final bool isEditSequenceMode;
  final Function(String, int) onSequenceChange;
  final List<OrderList>? orderSyncData;

  @override
  _DashboardOrderListState createState() => _DashboardOrderListState();
}

class _DashboardOrderListState extends ConsumerState<DashboardOrderList> {
  @override
  Widget build(BuildContext context) {
    // log('Order sync data from local storage: ${widget.orderSyncData?[0].orderId}');
    final orderListState = ref.watch(orderListNotifierProvider);
    final orderListData =
        orderListState.localOrderList ?? orderListState.orderList;

    if (orderListData?.userOrderList == null ||
        orderListData!.userOrderList.isEmpty) {
      return const Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Ionicons.document_text_outline,
                  size: 80, color: Colors.grey),
              SizedBox(height: 20),
              Text(
                'No Orders Found.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 20,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      );
    }

    return _buildContent(ref);
  }

  Widget _buildContent(WidgetRef ref) {
    Future<void> refreshData() async {
      log(' refresh initiated ');
      await ref.read(orderListNotifierProvider.notifier).fetchOrderList();
    }

    return Expanded(
      child: RefreshIndicator(
        onRefresh: refreshData,
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHorizontalScrollCard(),
              _buildVerticalOrderCards(ref),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHorizontalScrollCard() {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.only(left: 8.0),
      child: const DashboardHorizontalCard(),
    );
  }

  Widget _buildVerticalOrderCards(WidgetRef ref) {
    final orderListState = ref.watch(orderListNotifierProvider);
    final orderListData =
        orderListState.localOrderList ?? orderListState.orderList;
    final itemList = orderListData!.userOrderList[0].userItemList;
    final shippingAddress = orderListData.shippingAddress;

    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: List.generate(itemList.entries.length, (entryIndex) {
          final entry = itemList.entries.elementAt(entryIndex);
          final key = entry.key; // For example, '50106'
          final orders = entry.value; // List of 'OrderList' instances

          // log('ordersData----> ${orders.length} ${orders} ');

          return Column(
            children: List.generate(
              1, // here added 1, cause we have to show only one order card
              (index) {
                final item =
                    orders[index]; // Get the individual 'OrderList' item

                List<OrderList>? correspondingOrder;
                if (widget.orderSyncData != null) {
                  correspondingOrder = widget.orderSyncData!
                      .where((syncOrder) => syncOrder.orderId == item.orderId)
                      .toList();

                  // If no matches found, make it null
                  if (correspondingOrder.isEmpty) {
                    correspondingOrder = null;
                  }
                }

                return OrderCard(
                  address:
                      '${shippingAddress[key]?.address}, ${shippingAddress[key]?.address2}',
                  orders: orders,
                  orderSyncData: correspondingOrder,
                  addressId: shippingAddress[item.userId]?.addressId ?? '0',
                  onSequenceChange: widget.onSequenceChange,
                  isEditSequenceMode: widget.isEditSequenceMode,
                  cardIndex:
                      entryIndex + 1, // Pass the entryIndex as the cardIndex
                );
              },
            ),
          );
        }),
      ),
    );
  }
}
