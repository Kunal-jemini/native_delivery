import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:native_delivery/constants/api_constants.dart';
import 'package:native_delivery/models/order_list_model.dart';
import 'package:native_delivery/screens/dashboard_screen.dart';
import 'package:native_delivery/screens/login_screen.dart';
import 'package:native_delivery/utiils/check_internet_connection.dart';
import 'package:native_delivery/utiils/get_user_location.dart';
import 'package:native_delivery/utiils/location_permission_dialog.dart';
import 'package:native_delivery/utiils/order_sync_local_storage.dart';
import 'package:native_delivery/utiils/user_local_storage.dart';
import 'package:image/image.dart' as img;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:native_delivery/widgets/dashboard_order_list.dart';

class OrderDeliveredService {
  final UserLocalStorage _userLocalStorage = UserLocalStorage();
  final OrderSyncLocalStorage _orderSyncLocalStorage = OrderSyncLocalStorage();

  // Method to compress the image
  // Future<String> compressImage(String imagePath) async {
  //   // Load the image from the file
  //   final imageFile = File(imagePath);
  //   final imageBytes = await imageFile.readAsBytes();

  //   // Decode the image to manipulate it
  //   img.Image? originalImage = img.decodeImage(imageBytes);

  //   // Resize the image to a smaller width (e.g., 400px) for lower quality
  //   img.Image resizedImage = img.copyResize(originalImage!,
  //       width: 400); // Resize to a width of 400px

  //   // Encode the image back to a file in JPEG format with low quality
  //   final compressedBytes =
  //       img.encodeJpg(resizedImage, quality: 50); // Set quality to 50 (0-100)

  //   // Create a new file to save the compressed image
  //   final compressedImageFile = await imageFile.writeAsBytes(compressedBytes);

  //   return compressedImageFile.path; // Return the path of the compressed image
  // }

  // Future<void> uploadImageToImgbb(String imagePath) async {
  //   final uri = Uri.parse(
  //       'https://api.imgbb.com/1/upload?key=7c2214acd77a97b67fd7291bf302f541');
  //   var request = http.MultipartRequest('POST', uri);

  //   String compressedImagePath = await compressImage(imagePath);

  //   log('compressImagePath------> $compressedImagePath');

  //   // Add the image file to the request
  //   request.files.add(await http.MultipartFile.fromPath(
  //     'image', // parameter name for the file
  //     compressedImagePath,
  //   ));

  //   try {
  //     // Send the request
  //     var response = await request.send();

  //     if (response.statusCode == 200) {
  //       final responseBody = await response.stream.bytesToString();
  //       log('File uploaded successfully: $responseBody');
  //     } else {
  //       log('Failed to upload file: ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     log('Error uploading file: $e');
  //   }
  // }

// Function to submit the order delivered
  Future<Map<String, dynamic>> submitOrderDelivery(BuildContext context,
      List<OrderList> order, String imagePath, String reason,
      [String? additionalRemarkStatus]) async {
    try {
      // Check connectivity
      bool hasInternet = await isConnectedToInternet();

      if (!hasInternet) {
        // Store order data locally if there is no internet connection
        await _orderSyncLocalStorage.storeOrderData(
            order, imagePath, additionalRemarkStatus ?? '');
        log('No internet connection. Order data stored locally.');
        return Future.error(
            'No internet connection. Order data stored locally.');
      }

      Map<String, dynamic>? userData = await _userLocalStorage.getUserData();

      // Check if userData is null and navigate to LoginScreen
      if (userData == null) {
        _showErrorAndNavigateToLogin(context);
        return Future.error('User credentials not found');
      }

      Position? position = await getUserLocation();
      log('position $position');

      if (position == null) {
        showLocationPermissionDialog(context);
        return Future.error('Location is disabled');
      }

      // String compressedImagePath = await compressImage(imagePath);

      // log('compressImagePath------> $compressedImagePath');

      // Get today's date and format it as 'yyyy-MM-dd'
      String todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
      String todayDateTime =
          DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
      // Create order_detail as a list of maps
      List<Map<String, dynamic>> orderDetail = [
        {
          'order_id': order[0].orderId, // Use the order ID from the OrderList
          'order_items': order.map((singleOrder) {
            return {
              'delivery_type': '1',
              'order_item_id': singleOrder.orderItemId,
              'order_qty': singleOrder.qty.toString(),
              'reason': reason,
            };
          }).toList(),
          'order_type': order[0].orderType
        }
      ];

      // Create a MultipartRequest
      var request = http.MultipartRequest(
          'POST', Uri.parse(APIConstants.orderDeliveredUrl));

      // Add form fields from the model using addAll
      request.fields.addAll({
        'auth_token': userData['auth_token'],
        'parent_db_id': userData['parent_db_id'] ?? '',
        'delivery_boy_id': userData['id'],
        'user_id': order[0].userId,
        'address_id': order[0].shippingId,
        'delivery_date': todayDate.toString(),
        'distance': '1',
        'additionl_remmark_status': additionalRemarkStatus ?? '',
        'additionl_remmark_id': order[0].additionalRemarkId ?? '',
        'order_detail': jsonEncode(orderDetail),
        'driver_lat': position.latitude.toString(),
        'driver_long': position.longitude.toString(),
        'payment_collect_type': order[0].paymentType,
        'payment_type': order[0].paymentType,
        'img_latitude': position.latitude.toString(),
        'img_logitude': position.longitude.toString(),
        'img_time': todayDateTime.toString(),
        // 'proof_image': imagePath,
      });

      log('request_fields----> ${request.fields}');

      // return {'success': 'false'};
      String timeNow = DateFormat('HH-mm-ss').format(DateTime.now());
      String uniqueFileName = 'pod-image-$todayDate-$timeNow.jpg';
      // Add proof_image as a file
      var file = await http.MultipartFile.fromPath('proof_image', imagePath,
          filename:
              uniqueFileName // the key name expected by your API for the file
          // the path to the file from the XFile object
          );
      request.files.add(file);

      log('Sending data to API:');
      log('Request URL: ${request.url}');
      log('Request Fields: ${request.fields}');
      log('Request Files: ${file.field} -> ${file.filename} -> ${file.length}');

      log('File Details: ${request.files.map((file) => 'Field: ${file.field}, Filename: ${file.filename}, Length: ${file.length}').toList()}');

      // Send the request
      http.StreamedResponse response = await request.send();

      log('responseData---------> ${response.statusCode} ');
      final responseBody = await response.stream.bytesToString();
      final Map<String, dynamic> data = jsonDecode(responseBody);

      if (response.statusCode == 200) {
        log('Order Deliver or Undeliver Response------- $data');
        return data;
      } else {
        throw Exception(
            'Failed to deliver the order ${response.statusCode} $data');
      }
    } catch (error) {
      log('Error submitting order delivery------: $error');
      throw Exception('Error submitting order delivery');
    }
  }

// Function to submit the order undelivered
  Future<Map<String, dynamic>> submitOrderUndelivered(BuildContext context,
      List<OrderList> order, String imagePath, String reason) async {
    try {
      Map<String, dynamic>? userData = await _userLocalStorage.getUserData();

      // Check if userData is null and navigate to LoginScreen
      if (userData == null) {
        _showErrorAndNavigateToLogin(context);
        return Future.error('User credentials not found');
      }

      Position? position = await getUserLocation();
      log('position $position');

      if (position == null) {
        showLocationPermissionDialog(context);
        return Future.error('Location is disabled');
      }

      // Get today's date and format it as 'yyyy-MM-dd'
      String todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

      // Create order_detail as a list of maps
      List<Map<String, dynamic>> orderDetail = [
        {
          'order_id': order[0].orderId, // Use the order ID from the OrderList
          'order_items': order.map((singleOrder) {
            return {
              'delivery_type': '0',
              'order_item_id': singleOrder.orderItemId,
              'order_qty': singleOrder.qty.toString(),
              'reason': reason,
            };
          }).toList(),
          'order_type': order[0].orderType
        }
      ];

      // Create a MultipartRequest
      var request = http.MultipartRequest(
          'POST', Uri.parse(APIConstants.orderDeliveredUrl));

      // Add form fields from the model using addAll
      request.fields.addAll({
        'auth_token': userData['auth_token'],
        'parent_db_id': userData['parent_db_id'] ?? '',
        'delivery_boy_id': userData['id'],
        'user_id': order[0].userId,
        'address_id': order[0].shippingId,
        'delivery_date': todayDate.toString(),
        'distance': '1', //
        'order_detail': jsonEncode(orderDetail),
        'driver_lat': position.latitude.toString(),
        'driver_long': position.longitude.toString(),
        'payment_collect_type': order[0].paymentType,
        'payment_type': order[0].paymentType,
        'img_latitude': position.latitude.toString(),
        'img_logitude': position.longitude.toString(),
        'img_time': todayDate.toString(),
        'proof_image': imagePath,
      });
      log("request fields : ${request.fields}");
      // Send the request
      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final Map<String, dynamic> data = jsonDecode(responseBody);
        log('Order Deliver or Undeliver Response------- $data');
        return data;
      } else {
        throw Exception('Failed to deliver the order $response');
      }
    } catch (error) {
      log('Error submitting order delivery: $error');
      throw Exception('Error submitting order delivery');
    }
  }

  // Function to get the undelivered reasongs
  Future<Map<String, dynamic>> orderUndeliveryReason() async {
    try {
      // Create a MultipartRequest
      var request = http.MultipartRequest(
          'POST', Uri.parse(APIConstants.orderUnDeliveredReasonUrl));

      // Send the request
      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final Map<String, dynamic> data = jsonDecode(responseBody);
        return data;
      } else {
        throw Exception('Failed to deliver the order $response');
      }
    } catch (error) {
      log('Error submitting order delivery: $error');
      throw Exception('Error submitting order delivery');
    }
  }

  void _showErrorAndNavigateToLogin(BuildContext context) {
    // Show an error message (you can customize this to your needs)
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('User credentials not found. Please log in again.'),
        backgroundColor: Colors.red,
      ),
    );

    // Navigate to the LoginScreen
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }
}
