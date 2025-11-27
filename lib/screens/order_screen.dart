import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:intl/intl.dart'; // For formatting the date
import 'package:native_delivery/models/completed_order_model.dart';
import 'package:native_delivery/models/order_list_model.dart';
import 'package:native_delivery/services/order_list_services.dart';
import 'package:native_delivery/utiils/skeleton_loading.dart';
import 'package:native_delivery/widgets/order_history_card.dart';
import '../widgets/order_date_filter_model.dart';
import '../widgets/bottom_nav.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  _OrderScreenState createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  DateTime _selectedDate = DateTime.now();
  final OrderListService _orderListService = OrderListService();
  CompletedOrderModel? _completedOrderModel;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    try {
      setState(() {
        _isLoading = true;
      });

      Map<String, dynamic> data =
          await _orderListService.fetchCompletedOrders(_selectedDate);

      if (data['success'] == '1') {
        setState(() {
          _completedOrderModel = CompletedOrderModel.fromJson(data);
        });
      } else if (data['success'] == '2') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${data['text']}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (err) {
      log('Error fetching orders: $err');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onDateSelected(DateTime selectedDate) {
    setState(() {
      _selectedDate = selectedDate;
      _fetchOrders();
    });
  }

  // Function to show the filter modal
  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return OrderDateFilterModel(
          onDateSelected: _onDateSelected,
          initialDate: _selectedDate,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _isLoading
          ? const SkeletonLoading()
          : Column(
              children: [
                _buildOrderSummary(),
                _buildTotalCashCollection(),
                if (_completedOrderModel != null &&
                    _completedOrderModel!.completedOrders!.isNotEmpty)
                  _buildStatsRow(),
                Expanded(child: _buildOrderList()),
              ],
            ),
      bottomNavigationBar: BottomNav(
        selectedIndex: 1,
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.black,
      centerTitle: true,
      title: _buildAppBarTitle(),
      actions: [_buildFilterButton()],
    );
  }

  Row _buildAppBarTitle() {
    return Row(
      children: [
        const Text(
          "ORDERS",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 15),
        Text(
          DateFormat('dd MMM, yyyy').format(_selectedDate),
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Padding _buildFilterButton() {
    return Padding(
      padding: const EdgeInsets.only(right: 12.0),
      child: IconButton(
        icon: const Icon(
          Ionicons.filter_outline,
          size: 28,
          color: Colors.white,
        ),
        onPressed: _showFilterModal, // Call the function to show the modal
      ),
    );
  }

  Container _buildOrderSummary() {
    return Container(
      color: Colors.black,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          children: [
            RichText(
              text: TextSpan(
                children: [
                  const TextSpan(
                    text: "Delivered Orders ",
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                    ),
                  ),
                  TextSpan(
                    text: "${_completedOrderModel?.deliverOrderCount ?? '0'}",
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const TextSpan(
                    text: " / Undelivered ",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    text: "${_completedOrderModel?.undeliverCount ?? '0'}",
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Container _buildTotalCashCollection() {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.only(
          left: 16.0, right: 16.0, top: 8.0, bottom: 16.0),
      child: Row(
        children: [
          const Text(
            "Total Cash Collection: ",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            "₹ ${_completedOrderModel?.totalCash ?? '0'}",
            style: const TextStyle(
              color: Colors.greenAccent,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Container _buildStatsRow() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(
          top: BorderSide(color: Colors.grey.shade400),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildStatItem(
              "Collected Time", _completedOrderModel?.collectionTime ?? 'N/A'),
          _buildStatItem(
              "Completed Time", _completedOrderModel?.completedTime ?? 'N/A'),
          _buildStatItem("Distance", '${_completedOrderModel?.distance} KM'),
        ],
      ),
    );
  }

  Expanded _buildStatItem(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(
              color: Colors.grey.shade400,
            ),
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4), // Space between text elements
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderList() {
    if (_completedOrderModel != null &&
        _completedOrderModel!.completedOrders!.isNotEmpty) {
      // log('completed order data-------> ${_completedOrderModel?.completedOrders} ');
      return ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _completedOrderModel!.completedOrders!.length,
        itemBuilder: (context, index) {
          final order = _completedOrderModel!.completedOrders![index];
          final orderData = _completedOrderModel!.completedOrders![index];
          final modeDelivery =
              _completedOrderModel!.completedOrders![index].deliveryMode;

          // Map each item in userItemList to an OrderList object
          final orderListData = order.userItemList!.map((item) {
            return OrderList(
              productImage: item.productImage,
              productName: item.productName,
              productUnit: item.productUnit,
              productWeight: item.productWeight,
              fullName: order.userName,
              qty: item.qty,
              itemStatus: item.itemStatus,
              deliveryDate: item.deliveryDate,
              userId: order.userId,
              addressId: order.addressId,
              modeDelivery: modeDelivery,
              reason: item.reason,
            );
          }).toList();

          return OrderHistoryCard(
            key: ValueKey(order.addressId),
            address:
                '${orderData.address?.address}, ${orderData.address?.address2}',
            completedOrder: orderData,
            order: orderListData,
          );
        },
      );
    } else {
      return const Center(
        child: Text(
          "No orders available",
          style: TextStyle(color: Colors.grey, fontSize: 18),
        ),
      );
    }
  }
}
