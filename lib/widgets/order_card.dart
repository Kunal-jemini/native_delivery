import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:native_delivery/models/order_list_model.dart';
import 'package:native_delivery/screens/capture_pod_screen.dart';
import 'package:native_delivery/screens/map_screen.dart';
import 'package:native_delivery/services/order_delivered_service.dart';
import 'package:native_delivery/utiils/loading.dart';
import 'package:native_delivery/utiils/order_delivered.dart';
import 'package:native_delivery/utiils/remark_dialog.dart';
import 'package:native_delivery/utiils/undelivered_reason_dialog.dart';
import '../screens/order_details_screen.dart';
import 'package:hugeicons/hugeicons.dart';

class OrderCard extends ConsumerWidget {
  final bool showButtons;
  final bool showEditSequenceButton;
  final dynamic addressId;
  final dynamic address;
  final List<OrderList> orders;
  final List<OrderList>? orderSyncData;
  final Function(String, int)? onSequenceChange;
  final bool isEditSequenceMode;
  final int? cardIndex;

  const OrderCard({
    super.key,
    this.showButtons = true,
    this.showEditSequenceButton = true,
    required this.addressId,
    required this.address,
    required this.orders,
    this.orderSyncData,
    this.onSequenceChange,
    required this.isEditSequenceMode,
    this.cardIndex,
  });

  Future<List<dynamic>> _fetchUndeliveredReasons(BuildContext context) async {
    try {
      Loading.show(context);
      OrderDeliveredService orderDeliveredService = OrderDeliveredService();
      final response = await orderDeliveredService.orderUndeliveryReason();
      return response['UndeliveryReason'] ?? [];
    } catch (e) {
      log('Error fetching undelivered reasons: $e');
      return [];
    } finally {
      if (context.mounted) {
        Loading.hide(context);
      }
    }
  }

// Function to handle Undelivered
  void _showUndeliveredReasonDialog(BuildContext context, WidgetRef ref) async {
    final reasons = await _fetchUndeliveredReasons(context);
    if (context.mounted) {
      showUndeliveredReasonDialog(
          context, reasons, addressId, address, orders, ref);
    }
  }

  // Future<void> _pickImage(BuildContext context) async {
  //   final ImagePicker picker = ImagePicker();
  //   showDialog(
  //     context: context,
  //     builder: (dialogContext) => AlertDialog(
  //       backgroundColor: Colors.white,
  //       shape: RoundedRectangleBorder(
  //         borderRadius: BorderRadius.circular(4),
  //       ),
  //       titlePadding: EdgeInsets.zero,
  //       title: Container(
  //         padding: const EdgeInsets.all(15),
  //         decoration: BoxDecoration(
  //           color: Colors.grey.shade300,
  //           borderRadius: const BorderRadius.only(
  //             topLeft: Radius.circular(4),
  //             topRight: Radius.circular(4),
  //           ),
  //         ),
  //         child: const Text(
  //           'Choose an option',
  //           style: TextStyle(
  //             color: Colors.black,
  //             fontWeight: FontWeight.w600,
  //             fontSize: 20,
  //           ),
  //           textAlign: TextAlign.center,
  //         ),
  //       ),
  //       content: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           ListTile(
  //             leading: const Icon(
  //               Icons.camera_alt,
  //               color: Colors.black,
  //             ),
  //             title: const Text(
  //               'Camera',
  //               style: TextStyle(
  //                 color: Colors.black,
  //                 fontSize: 18,
  //               ),
  //             ),
  //             onTap: () async {
  //               Navigator.of(dialogContext).pop();
  //               final XFile? image =
  //                   await picker.pickImage(source: ImageSource.camera);
  //               if (context.mounted) {
  //                 _handlePickedImage(context, image);
  //               }
  //             },
  //           ),
  //           Divider(
  //             color: Colors.grey[400],
  //             thickness: 0.5,
  //             indent: 20,
  //             endIndent: 20,
  //           ),
  //           ListTile(
  //             leading: const Icon(
  //               Icons.photo,
  //               color: Colors.black,
  //             ),
  //             title: const Text(
  //               'Gallery',
  //               style: TextStyle(
  //                 color: Colors.black,
  //                 fontSize: 18,
  //               ),
  //             ),
  //             onTap: () async {
  //               Navigator.of(dialogContext).pop();
  //               final XFile? image =
  //                   await picker.pickImage(source: ImageSource.gallery);
  //               if (context.mounted) {
  //                 _handlePickedImage(context, image);
  //               }
  //             },
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // void _handlePickedImage(BuildContext context, XFile? image) {
  //   if (image != null) {
  //     if (!context.mounted) return;
  //     Navigator.push(
  //       context,
  //       MaterialPageRoute(
  //         builder: (context) => ImagePreviewScreen(
  //           imagePath: image.path,
  //           order: orders[0],
  //           addressId: addressId,
  //           address: address,
  //         ),
  //       ),
  //     );
  //   }
  // }

// Funcion to handle Delivered
  // Future<void> _pickImageFromCamera(BuildContext context) async {
  //   final ImagePicker picker = ImagePicker();
  //   final XFile? image = await picker.pickImage(source: ImageSource.camera);

  //   // log('image data-----> ${image?.path}');

  //   if (image != null) {
  //     if (!context.mounted) return;
  //     Navigator.push(
  //       context,
  //       MaterialPageRoute(
  //         builder: (context) => ImagePreviewScreen(
  //           imagePath: image.path,
  //           order: orders[0],
  //           addressId: addressId,
  //           address: address,
  //         ),
  //       ),
  //     );
  //   }
  // }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // log('address---> ${address} ${addressId} ');
    // final order = orders[0].fullName;
    final String? startDateString = orders[0].startDate;
    DateTime? startDate;
    bool isNewOrder = false;
    if (startDateString != null && startDateString.isNotEmpty) {
      startDate = DateTime.parse(startDateString);
      isNewOrder = DateTime.now().difference(startDate).inDays <= 7;
    }
    // log("$order : $startDate");
    // log("$isNewOrder");
    return GestureDetector(
      onTap: () {
        if (!isEditSequenceMode) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OrderDetailsScreen(
                order: orders,
                address: address,
              ),
            ),
          );
        }
      },
      child: Container(
          margin: const EdgeInsets.only(bottom: 16.0),
          decoration: BoxDecoration(
            color: isNewOrder ? Colors.green.shade50 : Colors.white,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: Colors.grey.shade300,
              width: 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: 2.0, horizontal: 16.0), // Add padding here
                child: _buildTitleRow(context, ref, isNewOrder),
              ),
              const SizedBox(height: 4),

              // Conditionally render the red strip if additionalRemark is not null or empty
              if (orders[0].additionalRemark != null &&
                  orders[0].additionalRemark!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: 2.0, horizontal: 16.0),
                  child: Container(
                    width: double.infinity,
                    color: Colors.red,
                    padding: const EdgeInsets.all(4.0),
                    child: Text(
                      orders[0].additionalRemark!,
                      style: const TextStyle(
                        color: Colors.white, // Text color
                        fontWeight: FontWeight.bold, // Bold text
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.start, // Align text to the start
                    ),
                  ),
                ),

              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: 2.0, horizontal: 16.0), // Add padding here
                child: _buildUserItemList(isNewOrder),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: 2.0, horizontal: 16.0), // Add padding here
                child: _buildAddressSection(context),
              ),
              if (showButtons) _buildButtonSection(context, ref),
            ],
          )),
    );
  }

  // Extracted widget for the title row
  Widget _buildTitleRow(BuildContext context, WidgetRef ref, bool isNewOrder) {
    // build DeliverMode Icon
    HugeIcon deliveryModeIcon() {
      final deliveryMode = orders[0].modeDelivery;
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

    // build Textinput box
    Widget buidTextInputBox() {
      // log('cardIndex-----> $cardIndex');
      return Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Label on the left side of the input box
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Text(
              'Order Seq: $cardIndex',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.only(top: 10, right: 5),
            width: 45,
            height: 45,
            child: TextField(
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.black),
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                      4.0), // Optional: Adjust border radius
                  borderSide:
                      const BorderSide(color: Colors.grey), // Border color
                ),
                contentPadding: const EdgeInsets.symmetric(
                    vertical: 0, horizontal: 4), // Adjust padding
              ),
              onChanged: (value) {
                int? newSequence = int.tryParse(value);
                log('inputChanged-----> $value');
                if (newSequence != null) {
                  onSequenceChange!(orders[0].orderId, newSequence);
                }
              },
            ),
          ),
        ],
      );
    }

// Badge for new order
    Widget newOrderBadge() {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 6),
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'NEW',
          style: TextStyle(
            fontSize: 10,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (isNewOrder) newOrderBadge(),
          Expanded(
            child: Text(
              orders[0].fullName,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Row(
            children: [
              if (isEditSequenceMode) buidTextInputBox(),
              deliveryModeIcon(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserItemList(isNewOrder) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: orders.map<Widget>((item) {
          return Padding(
            padding: const EdgeInsets.only(right: 4.0),
            child: _buildImageAndLabel(item, isNewOrder),
          );
        }).toList(),
      ),
    );
  }

  // Extracted widget for the image and label
  Widget _buildImageAndLabel(dynamic item, isNewOrder) {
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
              child: FadeInImage.assetNetwork(
                placeholder:
                    'assets/place_holder.png', // Path to your placeholder image
                image: item.productImage,
                width: 35,
                height: 35,
                fit: BoxFit.contain,
                imageErrorBuilder: (context, error, stackTrace) {
                  // If there's an error loading the image, return a placeholder or error widget
                  return Image.asset(
                      width: 35,
                      height: 35,
                      fit: BoxFit.contain,
                      'assets/place_holder.png'); // Path to your error image
                },
              ),
            ),
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              color: isNewOrder ? Colors.green.shade50 : Colors.white,
              child: Text(
                item.qty.toString(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isNewOrder ? Colors.black : Colors.green,
                ),
              ),
            ),
          ],
        ),
        // const SizedBox(width: 8),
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

  // Extracted widget for the address section
  Widget _buildAddressSection(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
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
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Ionicons.navigate_circle_outline),
          onPressed: () {
            if (!isEditSequenceMode) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MapScreen(
                    address: address,
                    addressId: addressId,
                    orders: orders,
                  ),
                ),
              );
            }
          },
        ),
      ],
    );
  }

  // Extracted widget for the button section
  Widget _buildButtonSection(BuildContext context, WidgetRef ref) {
    return Container(
      // margin: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade300,
            width: 1.0,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          if (orderSyncData?[0].orderId == orders[0].orderId)
            _buildPendingButton(context, ref)
          else ...[
            _buildUndeliveredButton(context, ref),
            _buildDeliveredButton(context),
          ],
        ],
      ),
    );
  }

// Extracted widget for the Pending button
  Widget _buildPendingButton(BuildContext context, WidgetRef ref) {
    final orderDelivered = OrderDelivered();
    return Expanded(
      child: TextButton.icon(
        onPressed: () async {
          if (!isEditSequenceMode) {
            orderDelivered.submitOrderDelivery(
                context,
                orderSyncData!,
                orderSyncData?[0].imagePath,
                ref,
                orderSyncData?[0].additionalRemarkStatus);
          }
        },
        icon: Icon(
          Icons.hourglass_empty, // Icon representing pending status
          color: Colors.red.shade300, // Color for the pending icon
        ),
        label: Text(
          'PENDING',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.red.shade300, // Color for the pending text
          ),
        ),
        style: TextButton.styleFrom(
          backgroundColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
          ),
        ),
      ),
    );
  }

  // Extracted widget for the undelivered button
  Widget _buildUndeliveredButton(BuildContext context, WidgetRef ref) {
    return Expanded(
      child: TextButton.icon(
        onPressed: () {
          if (!isEditSequenceMode) {
            _showUndeliveredReasonDialog(context, ref);
          }
        },
        icon: const Icon(Ionicons.close, color: Colors.black),
        label: const Text(
          'UNDELIVER',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        style: TextButton.styleFrom(
          backgroundColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
          ),
        ),
      ),
    );
  }

  // Extracted widget for the delivered button
  Widget _buildDeliveredButton(BuildContext context) {
    return Expanded(
      child: TextButton.icon(
        onPressed: () {
          if (!isEditSequenceMode) {
            // Check if additionalRemark is available
            if (orders[0].additionalRemark != null &&
                orders[0].additionalRemark!.isNotEmpty) {
              // Show confirmation dialog for additional remark
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return RemarkDialog(
                    title: "Did you follow?",
                    message: "${orders[0].additionalRemark}",
                    confirmText: "Yes",
                    cancelText: "No",
                    onConfirm: () {
                      Navigator.pop(context); // Close the dialog
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CapturePODScreen(
                            order: orders,
                            addressId: orders[0].addressId,
                            address: address,
                            additionalRemarkStatus: "1",
                          ),
                        ),
                      );
                    },
                    onCancel: () {
                      Navigator.pop(context); // Close the dialog
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CapturePODScreen(
                            order: orders,
                            addressId: orders[0].addressId,
                            address: address,
                            additionalRemarkStatus: "0",
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            } else {
              // If no additional remark, directly open CapturePODScreen
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CapturePODScreen(
                    order: orders,
                    addressId: orders[0].addressId,
                    address: address,
                    additionalRemarkStatus: "",
                  ),
                ),
              );
            }
          }
        },
        icon: const Icon(Ionicons.checkmark, color: Colors.green),
        label: const Text(
          'DELIVER',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        style: TextButton.styleFrom(
          backgroundColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
          ),
        ),
      ),
    );
  }
}
