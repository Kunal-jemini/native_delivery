import 'dart:developer';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:native_delivery/providers/collect_order_provider.dart';
import 'package:native_delivery/services/collect_order_service.dart';
import 'package:native_delivery/utiils/loading.dart';

class DashboardCollectOrders extends ConsumerWidget {
  final Function onCollectOrder;

  DashboardCollectOrders({
    super.key,
    required this.onCollectOrder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderState = ref.watch(collectOrderNotifierProvider);
    log('dashboard collect orders data-----> ${orderState.localOrders?.todayTotalOrder}');

    // Determine which orders to display: localOrders or orders
    final ordersToDisplay =
        orderState.localOrders?.productList ?? orderState.orders?.productList;

    // Check if there are no orders to display
    if (ordersToDisplay == null || ordersToDisplay.isEmpty) {
      return const Expanded(
        child: Center(
          child: NoCollectOrders(),
        ),
      );
    }

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(
                    ordersToDisplay.length,
                    (index) {
                      final productName = ordersToDisplay[index].productName;
                      final productIndex = index;
                      return _buildTitleAndCard(
                          productName, productIndex, ordersToDisplay);
                    },
                  ),
                ),
              ),
            ),
          ),
          _buildBottomSection(context, orderState.orders?.todayTotalOrder),
        ],
      ),
    );
  }

  Widget _buildTitleAndCard(String title, int productIndex, List productList) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTitle(title),
        _buildHorizontalCard(productIndex, productList),
      ],
    );
  }

  Text _buildTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.black,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  SingleChildScrollView _buildHorizontalCard(
      int productIndex, List productList) {
    final product = productList[productIndex];

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 12.0),
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(
          product.productInfo?.length ?? 0,
          (index) {
            final productInfo = product.productInfo?[index];

            if (productInfo == null) {
              return const SizedBox.shrink();
            }

            final backgroundColors = [
              Colors.amber.shade50,
              Colors.blue.shade50,
              Colors.green.shade50,
              Colors.purple.shade50,
              Colors.pink.shade50,
              Colors.teal.shade50,
              Colors.orange.shade50,
            ];

            final random = math.Random();
            final randomIndex = random.nextInt(backgroundColors.length);
            final backgroundColor = backgroundColors[randomIndex];

            return Container(
              width: 170,
              margin: const EdgeInsets.only(top: 8.0),
              child: Card(
                color: backgroundColor,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: FadeInImage.assetNetwork(
                          placeholder:
                              'assets/place_holder.png', // Path to your placeholder image
                          image: product.productImage,
                          width: 30,
                          height: 60,
                          fit: BoxFit.cover,
                          imageErrorBuilder: (context, error, stackTrace) {
                            // If there's an error loading the image, return a placeholder or error widget
                            return Image.asset(
                                width: 30,
                                height: 60,
                                fit: BoxFit.cover,
                                'assets/place_holder.png'); // Path to your error image
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                productInfo.productName ?? 'Unknown',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${productInfo.productWeight ?? ''} ${productInfo.productUnit ?? ''} | Qty: ${productInfo.quantity ?? ''}",
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Container _buildBottomSection(BuildContext context, dynamic todayTotalOrder) {
    final CollectOrderService collectOrderService = CollectOrderService();

    return Container(
      width: double.infinity,
      color: Colors.grey[200],
      padding: const EdgeInsets.only(bottom: 16.0, left: 16.0, right: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 7),
            child: Text(
              "*$todayTotalOrder products collected from warehouse",
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                
                collectOrderService.orderCollection(onCollectOrder, context);
              },
              child: const Text(
                "COLLECT",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NoCollectOrders extends StatelessWidget {
  const NoCollectOrders({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Ionicons.document_text_outline,
          size: 80,
          color: Colors.grey,
        ),
        SizedBox(height: 20),
        Text(
          'There is no orders to collect.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
