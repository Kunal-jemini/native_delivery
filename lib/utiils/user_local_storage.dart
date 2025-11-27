import 'dart:developer';
//import 'dart:ffi';

import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class UserLocalStorage {
  Future<void> storeUserData(Map<String, dynamic> userInfo) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // Convert the user_info object to a JSON string
    String userInfoString = jsonEncode(userInfo);

    // Store the JSON string in SharedPreferences
    await prefs.setString('user_info', userInfoString);
  }

  Future<Map<String, dynamic>?> getUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userInfoString = prefs.getString('user_info');

    if (userInfoString != null) {
      // Convert the JSON string back to a Map
      Map<String, dynamic> userInfo = jsonDecode(userInfoString);
      return userInfo;
    }
    return null; // Return null if no data is found
  }

  Future<void> storeOrderCollected(bool orderCollected) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // Store the boolean value directly in SharedPreferences
    await prefs.setBool('order_collected', orderCollected);
  }

  Future<bool> checkOrderCollected() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool orderCollected = prefs.getBool('order_collected') ?? false;
    log('Order Collected Status: $orderCollected');
    return orderCollected;
  }

  Future<void> clearUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // Remove user data from SharedPreferences
    await prefs.remove('user_info');
  }
}
