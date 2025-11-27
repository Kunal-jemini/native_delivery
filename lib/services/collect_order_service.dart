import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart'; // Ensure you have this import
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:native_delivery/constants/api_constants.dart';
import 'package:native_delivery/screens/login_screen.dart';
import 'package:native_delivery/utiils/get_user_location.dart';
import 'package:native_delivery/utiils/loading.dart';
import 'package:native_delivery/utiils/location_permission_dialog.dart';
import 'package:native_delivery/utiils/user_local_storage.dart';

class CollectOrderService {
  final UserLocalStorage _userLocalStorage = UserLocalStorage();

  Future<http.Response> collectOrders() async {
    var uri = Uri.parse(APIConstants.collectUrl);

    Map<String, dynamic>? userData = await _userLocalStorage.getUserData();

    try {
      // Use MultipartRequest for form data
      var request = http.MultipartRequest('POST', uri);

      // Add form data fields
      request.fields['delivery_boy_id'] = userData?['id'];

      // Send the request
      var streamedResponse = await request.send();

      // Get the response
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return response; // Success
      } else {
        throw Exception('Failed to collect orders');
      }
    } catch (e) {
      throw Exception('Error occurred: $e');
    }
  }

  Future<Map<String, dynamic>> orderCollection(
      Function onCollectOrder, context) async {
    var uri = Uri.parse(APIConstants.orderCollectionUrl);
    try {
      Loading.show(context);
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
        return Future.error('Location Permission Disabled');
      }

      var request = http.MultipartRequest('POST', uri);

      request.fields.addAll({
        'auth_token': userData['auth_token'],
        'delivery_boy_id': userData['id'],
        'driver_long': position.longitude.toString(),
        'driver_lat': position.latitude.toString(),
      });

      // Send the request
      http.StreamedResponse response = await request.send();

      // Get the response
      final responseBody = await response.stream.bytesToString();
      final Map<String, dynamic> data = jsonDecode(responseBody);

      log('ented in collcet order service $data ');

      if (response.statusCode == 200) {
        if (data['success'] == '1') {
          await onCollectOrder();
        }
        return data; // Success
      } else {
        throw Exception('Failed to collect orders');
      }
    } catch (e) {
      throw Exception('Error occurred: $e');
    } finally {
      Loading.hide(context);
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
