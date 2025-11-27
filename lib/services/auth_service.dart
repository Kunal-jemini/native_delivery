import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import 'package:flutter/foundation.dart'; // Import this to use kIsWeb

class AuthService {
  // Login method
  Future<Map<String, dynamic>> login(String mobileNumber) async {
    try {
      // Use dummy FCM token
      String fcmToken = 'dummy_fcm_token';

      Map<String, String> deviceInfo = await getDeviceInfo();
      String deviceName = deviceInfo['deviceName']!;
      String deviceId = deviceInfo['deviceId']!;

      // Get location (latitude and longitude)
      Position position = await _determinePosition();
      String latitude = position.latitude.toString();
      String longitude = position.longitude.toString();

      var request = http.MultipartRequest(
        'POST',
        Uri.parse(APIConstants.loginUrl), // Your login API URL
      );

      request.fields.addAll({
        'phone_no': mobileNumber,
        'fcm_token': fcmToken, // Dummy FCM token
        'app_version': '1', // Example app version
        'device_name': deviceName, // Device name
        'login_from': '1', // Example login_from value
        'latitude': latitude,
        'longitude': longitude,
        'address': 'Sample Address', // Address (replace with actual if needed)
        'device_id': deviceId, // Unique device ID
        'key_hash':
            'zg3F+FbSLY0', // Example key hash (you may need to fetch it differently)
      });

      http.StreamedResponse response = await request.send();

      log('response from login-----> $response');

      final responseBody = await response.stream.bytesToString();
      final Map<String, dynamic> data = jsonDecode(responseBody);

      log('login response data----> $data');

      return data;
    } catch (error) {
      log('Error in login -----> $error');
      throw Exception('Error occurred during login: $error');
    }
  }

  Future<Map<String, dynamic>> verifyOtp(
      String mobileNumber, String otp, String driverId) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(APIConstants.verifyOTPUrl), // Your login API URL
      );

      request.fields.addAll({
        'phone_no': mobileNumber,
        'otp': otp,
        'driver_id': driverId,
      });

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final Map<String, dynamic> data = jsonDecode(responseBody);

        return data;
      } else {
        // Failed login
        return {'success': false, 'message': 'Inavlid Otp. Please try again.'};
      }
    } catch (error) {
      // Handle error and return error response
      return {'success': false, 'message': 'An error occurred: $error'};
    }
  }

  // Determine position using Geolocator
  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    // Check location permissions
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    // Get the current position
    return await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high));
  }
}

Future<Map<String, String>> getDeviceInfo() async {
  DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
  String deviceName = 'Unknown Device';
  String deviceId = 'Unknown Device ID';

  if (kIsWeb) {
    // Provide alternative handling for web
    deviceName = 'Web Browser';
    deviceId = 'Web Device ID';
  } else if (Platform.isAndroid) {
    AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
    deviceName = androidInfo.model;
    deviceId = androidInfo.id;
  } else if (Platform.isIOS) {
    IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
    deviceName = iosInfo.utsname.machine;
    deviceId = iosInfo.identifierForVendor ?? 'Unknown Device ID';
  }

  return {'deviceName': deviceName, 'deviceId': deviceId};
}
