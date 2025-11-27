import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:native_delivery/providers/collect_order_provider.dart';

class DashboardHorizontalCard extends ConsumerStatefulWidget {
  const DashboardHorizontalCard({super.key});

  @override
  _DashboardHorizontalCardState createState() =>
      _DashboardHorizontalCardState();
}

class _DashboardHorizontalCardState
    extends ConsumerState<DashboardHorizontalCard> {
  @override
  Widget build(BuildContext context) {
    // Watch the orderState from the provider
    final orderState = ref.watch(collectOrderNotifierProvider);

    // Determine which data to use: local storage data or API data
    final productList =
        orderState.localOrders?.productList ?? orderState.orders?.productList;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 12.0),
      scrollDirection: Axis.horizontal,
      child: orderState.isLoading
          ? const Center(child: CircularProgressIndicator()) // Loading state
          : Row(
              children: productList?.expand((productItem) {
                    // Loop through product_list, then each product_info inside
                    return productItem.productInfo.map((productInfo) {
                      final productWeight = productInfo.productWeight ?? "0";
                      final productUnit = productInfo.productUnit ?? "Lit";
                      final quantity = productInfo.quantity ?? "0";

                      return Container(
                        width: 160,
                        margin: const EdgeInsets.only(right: 4),
                        child: Card(
                          color: Colors.white,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  productInfo.productName,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "$productWeight $productUnit | Qty: $quantity",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    });
                  })?.toList() ??
                  [],
            ),
    );
  }
}
