import 'dart:convert';
import 'dart:developer';

import 'package:native_delivery/constants/api_constants.dart';
import 'package:http/http.dart' as http;
import 'package:native_delivery/utiils/user_local_storage.dart';

class OrderDetailsService {
  final UserLocalStorage _userLocalStorage = UserLocalStorage();

  Future<Map<String, dynamic>> orderDetails(
      String userId, String addressId, String deliveryDate) async {
    var uri = Uri.parse(APIConstants.userOrderDetailUrl);

    try {
      Map<String, dynamic>? userData = await _userLocalStorage.getUserData();
      var request = http.MultipartRequest('POST', uri);

      request.fields.addAll({
        'auth_token': userData?['auth_token'],
        'delivery_boy_id': userData?['id'],
        'user_id': userId,
        'address_id': addressId,
        'delivery_date': deliveryDate,
      });

      log('requenst fields-----> ${request.fields} ');

      // Send the request
      http.StreamedResponse response = await request.send();

      // Get the response
      final responseBody = await response.stream.bytesToString();
      final Map<String, dynamic> data = await jsonDecode(responseBody);
      return data;
    } catch (error) {
      throw Exception('Error in fetching order details----> $error');
    }
  }
}
