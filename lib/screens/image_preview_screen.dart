import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:native_delivery/models/order_delivered_model.dart';
import 'package:native_delivery/models/order_list_model.dart';
import 'package:native_delivery/providers/order_list_provider.dart';
import 'package:native_delivery/screens/dashboard_screen.dart';
import 'package:native_delivery/services/order_delivered_service.dart';
import 'package:native_delivery/utiils/loading.dart';
import 'package:image_picker/image_picker.dart';

class ImagePreviewScreen extends ConsumerWidget {
  final String imagePath;
  final List<OrderList> order;
  final String addressId;
  final String address;
  final String additionalRemarkStatus;

  ImagePreviewScreen({
    required this.imagePath,
    required this.order,
    required this.addressId,
    required this.address,
    required this.additionalRemarkStatus,
    super.key,
  });

  final OrderDeliveredService _orderDeliveredService = OrderDeliveredService();

  // void _submitToImgbb() async {
  //   final response = await _orderDeliveredService.uploadImageToImgbb(imagePath);
  // }

  void _submitOrderDelivery(
      BuildContext context, List<OrderList> order, WidgetRef ref) async {
    try {
      Loading.show(context);
      final response = await _orderDeliveredService.submitOrderDelivery(
          context, order, imagePath, '', additionalRemarkStatus);
      log('response Data-----> $response');
      if (response['success'] == '1') {
        // if (!context.mounted) return; // Check again before interacting with UI
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order delivered successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        Loading.hide(context);

        // Refresh the order list state
        ref.read(orderListNotifierProvider.notifier).fetchOrderList();

        Navigator.push(context,
            MaterialPageRoute(builder: (context) => DashboardScreen()));
      } else {
        log('Error submitting order: ${response['text']}');
        if (!context.mounted) return;
        Loading.hide(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting order: ${response['text']}'),
            backgroundColor: Colors.amber.shade400,
          ),
        );
      }
    } catch (error) {
      // Handle errors (e.g., show an error message)
      Loading.hide(context);
      log('Error submitting order: $error');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error submitting order: $error'),
          backgroundColor: Colors.red,
        ),
      );
      Navigator.push(
          context, MaterialPageRoute(builder: (context) => DashboardScreen()));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    log('imagePath------> $imagePath');
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'SUBMIT PROOF',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.black,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Colors.redAccent,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                      10), // Rounded corners for the image
                  child: Image.file(
                    File(imagePath),
                    fit: BoxFit
                        .cover, // Ensure the image covers the available space
                    width: double.infinity, // Take the full width
                    height: double.infinity, // Take the full height
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Order Details Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 2), // Shadow position
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Order Details',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Order details with new styles
                  _buildDetailRow('Full Name:', order[0].fullName),
                  _buildDetailRow('Product Name:', order[0].productName),
                  _buildDetailRow('Address:', address),
                  _buildDetailRow('Order ID:', order[0].orderId),
                ],
              ),
            ),
            const SizedBox(height: 20),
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
                  _submitOrderDelivery(context, order, ref);
                  // _submitToImgbb();
                },
                child: const Text(
                  "SUBMIT",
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
      ),
    );
  }

  // Helper method to create detail rows with specified styles
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black, // Dark color for labels
              ),
            ),
          ),
          const SizedBox(width: 8), // Space between label and value
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14, // Slightly smaller for values
                fontWeight: FontWeight.w600,
                color: Colors.grey, // Light color for values
              ),
              overflow: TextOverflow.ellipsis, // Add ellipsis for overflow
              maxLines: 1, // Limit to one line
            ),
          ),
        ],
      ),
    );
  }
}
