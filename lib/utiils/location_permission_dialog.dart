import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

Future<void> showLocationPermissionDialog(BuildContext context) {
  return showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
              20), // More rounded corners for a modern look
        ),
        backgroundColor: Colors.white, // Light background for clarity
        title: const Row(
          children: [
            Icon(
              Icons.location_on,
              color: Colors.redAccent,
              size: 30, // Slightly bigger custom icon size
            ),
            SizedBox(width: 10), // Space between icon and text
            Expanded(
              child: Text(
                'Enable Location Access',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20, // Larger text for emphasis
                  color: Colors.black87, // Darker color for contrast
                ),
              ),
            ),
          ],
        ),
        content: const Text(
          'To use this feature, location access is required. Please enable it in your settings.',
          style: TextStyle(
            fontSize: 16, // Slightly bigger text for better readability
            height: 1.6, // Increased line height for readability
            color: Colors.black54, // Softer black for body text
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.grey, // Subtle color for cancel button
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8), // Button corner radius
              ),
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              openAppSettings(); // Open device settings
            },
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  Colors.black, // Themed button color to match the icon
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 12), // Spacing for a larger button
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8), // Button corner radius
              ),
              elevation: 2, // Add slight elevation for a shadow effect
            ),
            child: const Text(
              'Enable',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16, // Consistent with the rest of the dialog
                color: Colors.white, // White text to stand out
              ),
            ),
          ),
        ],
      );
    },
  );
}
