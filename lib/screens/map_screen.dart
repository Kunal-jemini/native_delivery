import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart'; // For converting address to coordinates
import 'package:geolocator/geolocator.dart'; // For geolocation
import 'package:native_delivery/models/order_list_model.dart';
import 'package:native_delivery/utiils/location_permission_dialog.dart';
import 'package:native_delivery/widgets/order_card.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:url_launcher/url_launcher.dart'; // For drawing routes

class MapScreen extends StatefulWidget {
  final String address;
  final String addressId;
  final List<OrderList> orders;

  const MapScreen(
      {super.key,
      required this.address,
      required this.addressId,
      required this.orders});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _controller;
  LatLng? _destinationLatLng;
  LatLng? _currentLocation;
  final Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _checkLocationPermission();
  }

  // Check Location Permission and then fetch the user's current location
  Future<void> _checkLocationPermission() async {
    var status = await Permission.location.status;

    if (status.isGranted) {
      _getUserLocation();
    } else if (status.isDenied) {
      // Request permission
      Permission.location.request().then((permissionStatus) {
        if (permissionStatus.isGranted) {
          _getUserLocation();
        } else {
          showLocationPermissionDialog(context);
        }
      });
    } else if (status.isPermanentlyDenied) {
      // If permission is permanently denied, prompt the user to enable it in settings
      showLocationPermissionDialog(context);
    } else {
      log('Location permission denied');
    }
  }

  // Fetch the user's current location using Geolocator
  Future<void> _getUserLocation() async {
    try {
      const LocationSettings locationSettings = LocationSettings(
        accuracy: LocationAccuracy.high,
      );
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      );

      log("Current Position:------ $position");

      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
      });

      // Now, get destination coordinates and then draw route
      _getCoordinatesFromAddress(widget.address);
    } catch (e) {
      log('Error fetching location: $e');
    }
  }

  // Convert an address into coordinates using Geocoding
  Future<void> _getCoordinatesFromAddress(String address) async {
    try {
      List<Location> locations =
          await locationFromAddress(address); // Geocoding location
      setState(() {
        _destinationLatLng =
            LatLng(locations.first.latitude, locations.first.longitude);
      });

      log('Destination Location: $_destinationLatLng');
      if (_currentLocation != null && _destinationLatLng != null) {
        _drawRoute(_currentLocation!, _destinationLatLng!);
      }
    } catch (error) {
      log('Error converting address: $error');

      // Show a Snackbar message to inform the user of the error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error converting address: ${error.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  // Draw a polyline route between the origin and destination
  Future<void> _drawRoute(LatLng start, LatLng end) async {
    PolylinePoints polylinePoints = PolylinePoints();

    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      googleApiKey:
          'AIzaSyCrfzqCTCtLMTs4hiSJWzBTaXjNKx0444E', // Replace with your actual API key
      request: PolylineRequest(
        origin: PointLatLng(start.latitude, start.longitude),
        destination: PointLatLng(end.latitude, end.longitude),
        mode: TravelMode.driving,
      ),
    );

    if (result.points.isNotEmpty) {
      List<LatLng> polylineCoordinates = result.points
          .map((point) => LatLng(point.latitude, point.longitude))
          .toList();

      setState(() {
        _polylines.add(Polyline(
          polylineId: const PolylineId('route'),
          points: polylineCoordinates,
          color: Colors.blue,
          width: 5,
        ));
      });
    } else {
      log('Route not found: ${result.status}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            const Text(
              'GPS TRACKING',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 10), // Space between title and button
            TextButton.icon(
              icon: const Icon(
                Icons.directions,
                color: Colors.white,
                size: 20,
              ),
              label: const Text(
                'DIRECTION',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: _openGoogleMaps,
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          // Google Map
          _currentLocation == null || _destinationLatLng == null
              ? const Center(child: CircularProgressIndicator())
              : GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _currentLocation!,
                    zoom: 13,
                  ),
                  onMapCreated: (controller) {
                    _controller = controller;
                  },
                  polylines: _polylines,
                  markers: {
                    Marker(
                      markerId: const MarkerId('start'),
                      position: _currentLocation!,
                      infoWindow: const InfoWindow(title: 'My Location'),
                    ),
                    Marker(
                      markerId: const MarkerId('end'),
                      position: _destinationLatLng!,
                      infoWindow: InfoWindow(title: widget.address),
                    ),
                  },
                ),

          // Card at the bottom of the screen
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: OrderCard(
              showButtons: true,
              showEditSequenceButton: false,
              addressId: '',
              address: widget.address,
              orders: widget.orders,
              isEditSequenceMode: false,
            ),
          ),
        ],
      ),
    );
  }

// Function to open Google Maps with the destination
  Future<void> _openGoogleMaps() async {
    if (_destinationLatLng != null) {
      final double lat = _destinationLatLng!.latitude;
      final double lng = _destinationLatLng!.longitude;
      final String googleMapsUrl =
          'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng';

      // Convert the String URL into a Uri
      final Uri googleMapsUri = Uri.parse(googleMapsUrl);

      // Check if the URL can be launched and then launch it
      if (await canLaunchUrl(googleMapsUri)) {
        await launchUrl(googleMapsUri);
      } else {
        log('Could not launch Google Maps');
      }
    } else {
      log('Destination coordinates not available');
    }
  }
}
