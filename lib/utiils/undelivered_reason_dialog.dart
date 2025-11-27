import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:native_delivery/models/order_list_model.dart';
import 'package:native_delivery/providers/order_list_provider.dart';
import 'package:native_delivery/screens/dashboard_screen.dart';
import 'package:native_delivery/services/order_delivered_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:native_delivery/utiils/loading.dart';

void showUndeliveredReasonDialog(
  BuildContext context,
  List<dynamic> reasons,
  String addressId,
  String address,
  List<OrderList> order,
  WidgetRef ref,
) {
  log("dialog open here lessssssssgoooooooooo:");

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext context) {
      String? selectedReason;
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  margin: const EdgeInsets.only(top: 24.0),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: const Center(
                    child: Text(
                      'UNDELIVERED REASON',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.separated(
                    separatorBuilder: (context, index) =>
                        Divider(color: Colors.grey.shade300),
                    itemCount: reasons.length,
                    itemBuilder: (BuildContext context, int index) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedReason = reasons[index]['name'];
                          });
                        },
                        child: ListTile(
                          leading: Radio<String>(
                            value: reasons[index]['name'],
                            groupValue: selectedReason,
                            onChanged: (String? value) {
                              setState(() {
                                selectedReason = value;
                              });
                            },
                          ),
                          title: Text(
                            reasons[index]['name'],
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade200,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        child: const Text(
                          'CANCEL',
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (selectedReason != null) {
                            _submitOrderDelivery(
                                context, order, ref, selectedReason!);
                          } else {
                            log('entered in no reason $selectedReason ');
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please select a reason'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        child: const Text(
                          'SUBMIT',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

void _submitOrderDelivery(BuildContext context, List<OrderList> order,
    WidgetRef ref, String selectedReason) async {
  try {
    OrderDeliveredService orderDeliveredService = OrderDeliveredService();
    Loading.show(context);
    final response = await orderDeliveredService.submitOrderUndelivered(
      context,
      order,
      "", // Use the appropriate image path if needed
      selectedReason,
    );

    log('response Data-----> $response');

    // Close the loading indicator first before handling dialog and snack bar
    Loading.hide(context);

    if (response['success'] == '1') {
      // Close the dialog using Navigator.pop
      Navigator.push(context,
          MaterialPageRoute(builder: (context) => const DashboardScreen()));
      // Add a small delay to ensure that the dialog is fully closed before showing the SnackBar
      Future.delayed(const Duration(milliseconds: 200), () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order Undelivered successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      });

      ref.read(orderListNotifierProvider.notifier).fetchOrderList();
    } else {
      // Show error snack bar if the submission was not successful
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error undelivering order: ${response['text']}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  } catch (error) {
    // Ensure that the Loading indicator is hidden if an error occurs
    Loading.hide(context);
    log('Error submitting order: $error');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error submitting order: $error'),
        backgroundColor: Colors.red,
      ),
    );
  }
}
