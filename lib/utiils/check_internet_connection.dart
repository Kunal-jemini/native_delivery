import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';

Future<bool> isConnectedToInternet() async {
  var connectivityResult = await Connectivity().checkConnectivity();

  if (connectivityResult == ConnectivityResult.none) {
    // No network connection available
    return false;
  }

  // Check if the device has an active internet connection
  try {
    final result = await InternetAddress.lookup('google.com');
    if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
      return true; // Internet is accessible
    }
  } catch (e) {
    return false; // Error checking internet connectivity
  }

  return false;
}
