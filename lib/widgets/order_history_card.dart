import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:native_delivery/models/completed_order_model.dart';
import 'package:native_delivery/models/order_list_model.dart';
import '../screens/order_details_screen.dart';

class OrderHistoryCard extends ConsumerWidget {
  final String address;
  final CompletedOrder completedOrder;
  final List<OrderList> order;

  const OrderHistoryCard({
    super.key,
    required this.address,
    required this.completedOrder,
    required this.order,
  });

  Widget _buildUserItemList(bool isUndelivered) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: completedOrder.userItemList!.map<Widget>((item) {
          return Padding(
            padding: const EdgeInsets.only(right: 4.0),
            child: _buildUserItem(item, isUndelivered),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildUserItem(dynamic item, bool isUndelivered) {
    bool isSample = item.productName.toLowerCase().contains('sample');
    return Column(
      children: [
        Stack(
          alignment: Alignment.topRight,
          children: [
            Container(
              margin: const EdgeInsets.only(right: 5),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(
                    color: isSample ? Colors.red : Colors.grey, width: 1.0),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.productImage,
                  width: 35,
                  height: 35,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              color: isUndelivered ? Colors.red.shade100 : Colors.white,
              child: Text(
                item.qty.toString(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isUndelivered ? Colors.black : Colors.green,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 8),
        Text(
          '${item.productWeight} ${item.productUnit}',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool isUndelivered = order[0].itemStatus == "3";
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrderDetailsScreen(
              order: order,
              address: address,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        decoration: BoxDecoration(
          color: isUndelivered ? Colors.red.shade100 : Colors.white,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: Colors.grey.shade300,
            width: 1.0,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(
              bottom: 2.0, left: 16.0, right: 16.0, top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 4),
              _buildUserItemList(isUndelivered),
              _buildAddressRow(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    HugeIcon deliveryModeIcon() {
      final deliveryMode = completedOrder.deliveryMode;
      if (deliveryMode == '0') {
        return const HugeIcon(
          icon: HugeIcons.strokeRoundedDoor,
          color: Colors.black,
          size: 24.0,
        );
      } else if (deliveryMode == '1') {
        return const HugeIcon(
          icon: HugeIcons.strokeRoundedFourFinger02,
          color: Colors.black,
          size: 24.0,
        );
      } else {
        return const HugeIcon(
          icon: HugeIcons.strokeRoundedSchoolBell02,
          color: Colors.black,
          size: 24.0,
        );
      }
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            completedOrder.userName,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        deliveryModeIcon(),
      ],
    );
  }

  Widget _buildAddressRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Icon(
            Icons.location_on,
            size: 20,
            color: Colors.black54,
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              address,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.black54,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
