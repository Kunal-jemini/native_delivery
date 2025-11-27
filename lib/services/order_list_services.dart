import 'dart:convert';
import 'dart:developer';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:native_delivery/constants/api_constants.dart';
import 'package:native_delivery/providers/order_list_provider.dart';
import 'package:native_delivery/utiils/user_local_storage.dart';

class OrderListService {
  final UserLocalStorage _userLocalStorage = UserLocalStorage();
  // Function to fetch the orders using form-data
  Future<http.Response> fetchOrders() async {
    try {
      Map<String, dynamic>? userData = await _userLocalStorage.getUserData();

      if (userData == null) {
        return Future.error('User Data not found try Login Again');
      }
      // Create a MultipartRequest
      var request =
          http.MultipartRequest('POST', Uri.parse(APIConstants.orderListUrl));

      request.fields.addAll({
        'auth_token': userData['auth_token'],
        'delivery_boy_id': userData['id'],
      });

      // Send the request
      var streamedResponse = await request.send();

      final response = await http.Response.fromStream(streamedResponse);

      // Check for success
      if (response.statusCode == 200) {
        return response;
      } else {
        throw Exception('Failed to fetch oreders');
      }
    } catch (error) {
      log('Error fetching orders: $error');
      throw Exception('Error fetching orders');
    }
  }

  // To fetch all
  Future<Map<String, dynamic>> fetchCompletedOrders(
      DateTime filterByDate) async {
    try {
      Map<String, dynamic>? userData = await _userLocalStorage.getUserData();

      if (userData == null) {
        return Future.error('User Data not found try Login Again');
      }

      String date = DateFormat('yyyy-MM-dd').format(filterByDate);

      // Create a MultipartRequest
      var request = http.MultipartRequest(
          'POST', Uri.parse(APIConstants.completedOrderUrl));

      request.fields.addAll({
        'auth_token': userData['auth_token'],
        'delivery_boy_id': userData['id'],
        'date': date,
      });

      // Send the request
      http.StreamedResponse response = await request.send();

      // Check for success
      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final Map<String, dynamic> data = jsonDecode(responseBody);
        return data;
      } else {
        throw Exception('Failed to fetch orders');
      }
    } catch (error) {
      log('Error fetching orders: $error');
      throw Exception('Error fetching orders');
    }
  }

  // Function to update the order sequence
  Future<Map<String, dynamic>> oldupdateOrderSequence(
      WidgetRef ref, String orderId, int sequenceIndex) async {
    try {
      Map<String, dynamic>? userData = await _userLocalStorage.getUserData();

      if (userData == null) {
        return Future.error('User Data not found, try Login Again');
      }

      final orderListState = ref.watch(orderListNotifierProvider);
      final itemList = orderListState.orderList!.userOrderList[0].userItemList;

      // Create a list to store orders with their positions
      List<MapEntry<String, int>> orderedList = [];
      itemList.forEach((key, orders) {
        for (var order in orders) {
          orderedList.add(MapEntry(order.orderId, orderedList.length + 1));
        }
      });

      // Check if the entered sequence index is within the valid range
      if (sequenceIndex < 1 || sequenceIndex > orderedList.length) {
        return Future.error(
            'Invalid sequence number. Please enter a number between 1 and ${orderedList.length}.');
      }

      // Log the original sequence list
      log('Original Ordered List: $orderedList');

      // Find the entry with the orderId and remove it
      final orderToMove = orderedList.firstWhere(
          (entry) => entry.key == orderId,
          orElse: () => MapEntry(orderId, sequenceIndex));
      orderedList.remove(orderToMove);

      // Insert the order at the new sequence index
      orderedList.insert(sequenceIndex - 1, MapEntry(orderId, sequenceIndex));

      // Reassign correct sequence numbers to each order
      Map<String, int> updatedSequenceList = {};
      for (int i = 0; i < orderedList.length; i++) {
        updatedSequenceList[orderedList[i].key] = i + 1;
      }

      // Log the updated sequence list
      log('Updated Sequence List: $updatedSequenceList');

      // Create a MultipartRequest
      var request = http.MultipartRequest(
          'POST', Uri.parse(APIConstants.orderSequenceUrl));

      request.fields.addAll({
        'delivery_boy_id': userData['id'],
        'order_seq': jsonEncode(updatedSequenceList),
      });

      // Send the request
      var response = await request.send();

      // Check for success
      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final Map<String, dynamic> data = jsonDecode(responseBody);
        log('Response Data: $data');
        return data;
      } else {
        throw Exception('Failed to update order sequence.');
      }
    } catch (error) {
      log('Error updating order sequence: $error');
      throw Exception('Error updating order sequence');
    }
  }

  // Function to update the order sequence
  Future<Map<String, dynamic>> updateOrderSequence(
      WidgetRef ref, Map<String, int> sequenceData) async {
    try {
      Map<String, dynamic>? userData = await _userLocalStorage.getUserData();

      if (userData == null) {
        return Future.error('User Data not found, try Login Again');
      }

      final orderListState = ref.watch(orderListNotifierProvider);
      final itemList = orderListState.orderList!.userOrderList[0].userItemList;

      // Create a list to store orders with their positions
      List<MapEntry<String, int>> orderedList = [];
      itemList.forEach((key, orders) {
        for (var order in orders) {
          orderedList.add(MapEntry(order.orderId, orderedList.length + 1));
        }
      });

      log('Original Ordered List: $orderedList');

      // Log the updated sequence list
      log('Sequence List Data------: $sequenceData');

      List<MapEntry<String, int>> updatedOrderList = [];

      // Iterate over the original orderedList
      for (var entry in orderedList) {
        // Check if the order ID exists in the sequenceData
        if (sequenceData.containsKey(entry.key)) {
          // If it exists, use the updated position from sequenceData
          updatedOrderList.add(MapEntry(entry.key, sequenceData[entry.key]!));
        } else {
          // If it doesn't exist, keep the original position from orderedList
          updatedOrderList.add(entry);
        }
      }

      // Log the updated order list to check the results
      log('Updated Order List: $updatedOrderList');

      // Convert the updatedOrderList to a Map<String, int>
      Map<String, int> updatedOrderMap = {
        for (var entry in updatedOrderList) entry.key: entry.value
      };

      // Log the final updated order map to verify the format
      log('Final Updated Order Map: $updatedOrderMap');

      // Create a MultipartRequest
      var request = http.MultipartRequest(
          'POST', Uri.parse(APIConstants.orderSequenceUrl));

      request.fields.addAll({
        'delivery_boy_id': userData['id'],
        'order_seq': jsonEncode(updatedOrderMap),
      });

      // Send the request
      var response = await request.send();

      // Check for success
      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final Map<String, dynamic> data = jsonDecode(responseBody);
        log('Response Data: $data');
        return data;
      } else {
        throw Exception('Failed to update order sequence.');
      }
    } catch (error) {
      log('Error updating order sequence: $error');
      throw Exception('Error updating order sequence');
    }
  }
}
