import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:native_delivery/constants/api_constants.dart';
import 'package:native_delivery/utiils/user_local_storage.dart';

class AdminDashboardService {
  final UserLocalStorage _userLocalStorage = UserLocalStorage();

  Future<http.Response> adminDashboardData() async {
    var uri = Uri.parse(APIConstants.adminDashboardUrl);

    Map<String, dynamic>? userData = await _userLocalStorage.getUserData();

    try {
      var request = http.MultipartRequest('POST', uri);

      request.fields.addAll({
        'role': userData?['role'],
        'id': userData?['id'],
        'auth_token': userData?['auth_token']
      });

      // send the request
      var streamResponse = await request.send();

      // Get the response
      final response = await http.Response.fromStream(streamResponse);

      if (response.statusCode == 200) {
        return response;
      } else {
        throw Exception('Failed to fetch admin dashboard data');
      }
    } catch (err) {
      log('Error while fetching admin dashboard Data $err');
      throw Exception('Error while fetching dashboard data');
    }
  }
}
