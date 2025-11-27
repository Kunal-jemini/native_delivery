// Fetch the user's current location using Geolocator
import 'dart:developer';

import 'package:geolocator/geolocator.dart';

Future<Position?> getUserLocation() async {
  try {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
    );
    Position position = await Geolocator.getCurrentPosition(
      locationSettings: locationSettings,
    );
    log("Current Position:------ $position");

    return position;
  } catch (e) {
    log('Error fetching location: $e');
    return null; // Return null if location fetching fails
  }
}
