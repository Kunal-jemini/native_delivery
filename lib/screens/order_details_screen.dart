import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:native_delivery/models/order_list_model.dart';
import 'package:native_delivery/screens/capture_pod_screen.dart';
import 'package:native_delivery/screens/image_preview_screen.dart';
import 'package:native_delivery/services/order_delivered_service.dart';
import 'package:native_delivery/services/order_details_service.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:native_delivery/utiils/loading.dart';
import 'package:native_delivery/utiils/remark_dialog.dart';
import 'package:native_delivery/utiils/undelivered_reason_dialog.dart';

class OrderDetailsScreen extends ConsumerStatefulWidget {
  final List<OrderList> order;
  final String address;

  const OrderDetailsScreen({
    super.key,
    required this.order,
    required this.address,
  });

  @override
  ConsumerState<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends ConsumerState<OrderDetailsScreen> {
  // Map<String, dynamic>? orderDetails;
  String _proofDateTime = '';
  String _proofImage = '';
  @override
  void initState() {
    super.initState();
    _fetchOrderDetails();
  }

  Future<void> _fetchOrderDetails() async {
    final orderDetailsService = OrderDetailsService();
    try {
      log('widget---- ${widget.order} ');

      Map<String, dynamic> response = await orderDetailsService.orderDetails(
          widget.order[0].userId,
          widget.order[0].addressId,
          '${widget.order[0].deliveryDate}');
      log('response data order dtails ------> ${response} ');
      if (response['success'] == '1') {
        setState(() {
          _proofDateTime = response['proof_datetimme'];
          _proofImage = response['proof_image'];
        });
      }
    } catch (err) {
      log('error in fetching order details $err');
    }
  }

  Widget _getDeliveryModeIconWithText() {
    String deliveryModeText;
    Widget icon;

    switch (widget.order[0].modeDelivery) {
      case '0':
        icon = const HugeIcon(
          icon: HugeIcons.strokeRoundedDoor,
          color: Colors.black,
          size: 24.0,
        );
        deliveryModeText = 'Door Step';
        break;
      case '1':
        icon = const HugeIcon(
          icon: HugeIcons.strokeRoundedFourFinger02,
          color: Colors.black,
          size: 24.0,
        );
        deliveryModeText = 'In Hand';
        break;
      case '2':
        icon = const HugeIcon(
          icon: HugeIcons.strokeRoundedSchoolBell02,
          color: Colors.black,
          size: 24.0,
        );
        deliveryModeText = 'Ring Bell';
        break;
      default:
        icon = const SizedBox();
        deliveryModeText = 'Unknown Mode';
        break;
    }

    return Row(
      children: [
        icon,
        const SizedBox(width: 5),
        Text(
          deliveryModeText,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
        ),
      ],
    );
  }

// For fetching the undelivered reasons
  Future<List<dynamic>> _fetchUndeliveredReasons(BuildContext context) async {
    try {
      Loading.show(context);
      OrderDeliveredService orderDeliveredService = OrderDeliveredService();
      final response = await orderDeliveredService.orderUndeliveryReason();
      log("reasons: ${response}");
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
    log("yahallo : $reasons");
    if (context.mounted) {
      log("entered in dialog");
      showUndeliveredReasonDialog(context, reasons, widget.order[0].addressId,
          widget.address, widget.order, ref);
    }
  }

// For picking the image to sent in in delivery
  Future<void> _pickImage(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
          ),
          child: const Text(
            'Choose an option',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w600,
              fontSize: 20,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.camera_alt,
                color: Colors.black,
              ),
              title: const Text(
                'Camera',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                ),
              ),
              onTap: () async {
                Navigator.of(dialogContext).pop();
                final XFile? image =
                    await picker.pickImage(source: ImageSource.camera);
                if (context.mounted) {
                  _handlePickedImage(context, image);
                }
              },
            ),
            Divider(
              color: Colors.grey[400],
              thickness: 0.5,
              indent: 20,
              endIndent: 20,
            ),
            ListTile(
              leading: const Icon(
                Icons.photo,
                color: Colors.black,
              ),
              title: const Text(
                'Gallery',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                ),
              ),
              onTap: () async {
                Navigator.of(dialogContext).pop();
                final XFile? image =
                    await picker.pickImage(source: ImageSource.gallery);
                if (context.mounted) {
                  _handlePickedImage(context, image);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

// For pushing the screen to the image preview screen
  void _handlePickedImage(BuildContext context, XFile? image) {
    if (image != null) {
      if (!context.mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ImagePreviewScreen(
            imagePath: image.path,
            order: widget.order,
            addressId: widget.order[0].addressId,
            address: widget.address,
            additionalRemarkStatus: "1",
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dynamic orderDetails = widget.order;
    log("order : $orderDetails");

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader('ORDER DETAIL'),
                    const SizedBox(height: 8),
                    _buildOrderDetailsCard(),
                    const SizedBox(height: 16),
                    if (widget.order[0].additionalRemark != null &&
                        widget.order[0].additionalRemark!.isNotEmpty)
                      _buildDeliveryInstructions(),
                    _buildSectionHeader('CUSTOMER DETAIL'),
                    const SizedBox(height: 8),
                    _buildCustomerDetailCard(),
                    const SizedBox(height: 16),
                    if (_proofImage.isNotEmpty) _buildProofImageSection(),
                  ],
                ),
              ),
            ),
          ),
          if (widget.order[0].itemStatus == '0' ||
              widget.order[0].itemStatus == '4')
            _buildDeliverButton(),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: Text(widget.order[0].fullName),
      backgroundColor: Colors.black,
      titleTextStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 24,
      ),
      foregroundColor: Colors.white,
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
    );
  }

  Widget _buildOrderDetailsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _buildDeliveryModeSection(),
          _buildDeliverOrdersSection(),
        ],
      ),
    );
  }

  Widget _buildDeliveryModeSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Delivery Mode :',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          Row(
            children: [
              _getDeliveryModeIconWithText(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeliverOrdersSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('DELIVER ORDERS'),
          const SizedBox(height: 8),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: FadeInImage.assetNetwork(
                  placeholder:
                      'assets/place_holder.png', // Path to your placeholder image
                  image: widget.order[0].productImage,
                  width: 50,
                  height: 50,
                  fit: BoxFit.contain,
                  imageErrorBuilder: (context, error, stackTrace) {
                    // If there's an error loading the image, return a placeholder or error widget
                    return Image.asset(
                        width: 50, height: 50, 'assets/place_holder.png');
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildProductDetails(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductDetails() {
    log('order status ----> ${widget.order[0].itemStatus} ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.order[0].productName,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${widget.order[0].productWeight} ${widget.order[0].productUnit} x ${widget.order[0].qty}',
              style: const TextStyle(fontSize: 12),
            ),
            if (widget.order[0].itemStatus == '3')
              Text(
                'Undelivered',
                style: TextStyle(
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                    fontSize: 12),
              ),
            if (widget.order[0].itemStatus == '1')
              Text(
                'Delivered',
                style: TextStyle(
                    color: Colors.green.shade600, fontWeight: FontWeight.w500),
              ),
            if (widget.order[0].itemStatus == '0' ||
                widget.order[0].itemStatus == '4')
              _buildUndeliverOption(),
          ],
        ),
        if (widget.order[0].reason != null)
          Text(
            '${widget.order[0].reason}',
            style: TextStyle(color: Colors.red.shade400, fontSize: 12),
          ),
      ],
    );
  }

  Widget _buildUndeliverOption() {
    return Row(
      children: [
        const Text(
          'Undeliver',
          style: TextStyle(
              fontWeight: FontWeight.w400, color: Colors.grey, fontSize: 12),
        ),
        const SizedBox(width: 5),
        SizedBox(
          width: 40,
          height: 20,
          child: Transform.scale(
            scale: 0.6,
            child: Switch(
              activeColor: Colors.green,
              value: true,
              onChanged: (value) {
                _showUndeliveredReasonDialog(context, ref);
              },
            ),
          ),
        ),
        const Text('Deliver', style: TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildDeliveryInstructions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('DELIVERY INSTRUCTIONS'),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.green.shade50,
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Text(widget.order[0].additionalRemark!,
              style: const TextStyle(fontSize: 14)),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildCustomerDetailCard() {
    return Container(
      color: Colors.white,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow('User Name :', widget.order[0].fullName),
          const SizedBox(height: 5),
          _buildDetailRow('Address :', widget.address),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(label,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ),
        Expanded(
          child: Text(value, style: const TextStyle(fontSize: 14)),
        ),
      ],
    );
  }

  Widget _buildProofImageSection() {
    log('delvervedatata--- $_proofDateTime ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('PROOF OF DELIVERY'),
        const SizedBox(height: 8),
        Row(
          children: [
            const Text(
              'Delivered Date: ',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              ' $_proofDateTime',
              style: const TextStyle(fontWeight: FontWeight.w400),
            ),
          ],
        ),
        const SizedBox(
          height: 9,
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: FadeInImage.assetNetwork(
            placeholder:
                'assets/place_holder.png', // Path to your placeholder image
            image: _proofImage,
            width: double.infinity,
            height: 300,
            fit: BoxFit.contain,
            imageErrorBuilder: (context, error, stackTrace) {
              // If there's an error loading the image, return a placeholder or error widget
              return Image.asset(
                  width: double.infinity,
                  height: 300,
                  'assets/place_holder.png'); // Path to your error image
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDeliverButton() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SizedBox(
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
            if (widget.order[0].additionalRemark != null &&
                widget.order[0].additionalRemark!.isNotEmpty) {
              // Show confirmation dialog for additional remark
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return RemarkDialog(
                    title: "Did you follow?",
                    message: widget.order[0].additionalRemark!,
                    confirmText: "Yes",
                    cancelText: "No",
                    onConfirm: () {
                      Navigator.pop(context); // Close the dialog
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CapturePODScreen(
                            order: widget.order,
                            addressId: widget.order[0].addressId,
                            address: widget.address,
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
                            order: widget.order,
                            addressId: widget.order[0].addressId,
                            address: widget.address,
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
                    order: widget.order,
                    addressId: widget.order[0].addressId,
                    address: widget.address,
                    additionalRemarkStatus: "",
                  ),
                ),
              );
            }
          },
          child: const Text(
            "DELIVER",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
