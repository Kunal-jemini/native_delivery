// Import the necessary packages and screens
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:native_delivery/screens/verify_otp_screen.dart';
import 'package:native_delivery/utiils/check_location_permission.dart';
import 'package:native_delivery/utiils/confirm_dialog.dart';
import 'package:native_delivery/utiils/error_dialog.dart';
import 'package:native_delivery/utiils/loading.dart';
import 'package:native_delivery/utiils/location_permission_dialog.dart';
import 'package:native_delivery/utiils/remark_dialog.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/auth_service.dart'; // Make sure to import your AuthService
import 'package:awesome_dialog/awesome_dialog.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneController = TextEditingController();
  bool _hasError = false;
  String _errorMessage = '';
  bool _isLoading = true;

  // Instance of AuthService
  final AuthService _authService = AuthService();

  @override
  void initState() {
    // isLocationEnabled();
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    bool locationPermission = await isLocationPermissionEnabled();
    bool cameraPermission = await isCameraEnabled();

    if (!locationPermission) {
      _showPermissionDialog('Location');
    }

    if (!cameraPermission) {
      _showPermissionDialog('Camera');
    }
  }

  Future<void> _showPermissionDialog(String permission) async {
    await showDialog(
      context: context,
      builder: (context) => RemarkDialog(
        title: '$permission Permission Required',
        message:
            'Please enable $permission permission in your settings to proceed.',
        confirmText: 'Settings',
        cancelText: 'Cancel',
        onConfirm: () async {
          Navigator.pop(context); // Close the dialog
          await openAppSettings(); // Open app settings
        },
        onCancel: () {
          Navigator.pop(context);
        },
      ),
    );
  }

  Future<void> handleLogin() async {
    // Clear any previous error messages

    bool locationPermission = await isLocationPermissionEnabled();

    log('locationPermission---> $locationPermission');

    if (!locationPermission) {
      if (!mounted) return;
      showLocationPermissionDialog(context);
      return;
    }
    setState(() {
      _hasError = false;
      _errorMessage = '';
    });

    // Validate mobile number
    String phoneNumber = _phoneController.text.trim();
    if (phoneNumber.isEmpty) {
      _setError('Enter Mobile Number');
      return;
    }

    if (phoneNumber.length != 10) {
      _setError('Mobile Number is not valid');
      return;
    }

    try {
      // Validate the form
      if (!_formKey.currentState!.validate()) {
        _setError('Invalid form submission');
        return;
      }

      if (!mounted) return;
      Loading.show(context);
      final response = await _authService.login(phoneNumber);

      if (response['success'] == '1') {
        final responseData = response['delivery_info'];
        final String phoneNumber = responseData['phone_number'];
        final String driverId = responseData['id'];
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => VerifyOtpScreen(
              phoneNumber: phoneNumber,
              driverId: driverId,
            ),
          ),
        );
      } else {
        log('Invalid credentails');
        log('response----> ${response['text']}  ');
        _showErrorDialog(response['text']);
      }
    } catch (error) {
      log('An Error occurred: $error');
      String errorMessage =
          error.toString().replaceAll('Exception:', '').trim();
      _showErrorDialog(errorMessage);
    }
  }

// Helper function to set error message
  void _setError(String message) {
    setState(() {
      _hasError = true;
      _errorMessage = message;
    });
  }

  // Future<void> _showErrorDialog(String message) async {
  //   Loading.hide(context);
  //   AwesomeDialog(
  //           context: context,
  //           dialogType: DialogType.error,
  //           animType: AnimType.scale,
  //           title: 'Failed',
  //           desc: message,
  //           btnOkOnPress: () {},
  //           btnOkColor: Colors.red)
  //       .show();
  // }
  Future<void> _showErrorDialog(String message) async {
    Loading.hide(context);
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return ErrorDialog(
            message: message,
            onConfirm: () {
              Navigator.of(context).pop();
            },
          );
        });
  }

  // void _showErrorDialog(String message) {
  //   showDialog(
  //     context: Navigator.of(context)
  //         .context, // Fetches context directly from the Navigator
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         title: const Text('Failed'),
  //         content: Text(message),
  //         actions: <Widget>[
  //           TextButton(
  //             onPressed: () {
  //               Navigator.of(context)
  //                   .pop(); // Close the dialog when OK is pressed
  //             },
  //             child: const Text('OK'),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image
          Image.asset(
            'assets/login_bg.png',
            fit: BoxFit.cover,
          ),
          // Content on top of the background
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo at the top
                    Image.asset(
                      'assets/logo_png.png',
                      color: Colors.white,
                      width: 120, // Adjust size as needed
                      height: 120,
                    ),
                    const SizedBox(height: 40), // Add some spacing

                    // Card for login form
                    Card(
                      elevation: 4,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20.0, vertical: 55.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Text: Enter your mobile number
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.7,
                              child: const Text(
                                'ENTER YOUR \nMOBILE NUMBER',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),

                            Text(
                              "We will send you a confirmation code",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            // Mobile number input field
                            const SizedBox(height: 25),

                            Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextFormField(
                                    buildCounter: (context,
                                        {required currentLength,
                                        required isFocused,
                                        required maxLength}) {
                                      return const SizedBox.shrink();
                                    },
                                    maxLength: 10,
                                    controller: _phoneController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: 'Mobile Number',
                                      prefix: const Text("+91"),
                                      labelStyle: TextStyle(
                                        color: _hasError
                                            ? Colors.red
                                            : Colors.grey[600],
                                      ),
                                      enabledBorder: UnderlineInputBorder(
                                        borderSide: BorderSide(
                                          color: _hasError
                                              ? Colors.red
                                              : Colors.black,
                                          width:
                                              2, // Default thicker black border
                                        ),
                                      ),
                                      focusedBorder: UnderlineInputBorder(
                                        borderSide: BorderSide(
                                          color: _hasError
                                              ? Colors.red
                                              : Colors.blue,
                                          width: 2,
                                        ),
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 8, horizontal: 8),
                                    ),
                                  ),

                                  // Error message below input field
                                  if (_hasError)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        _errorMessage,
                                        style: const TextStyle(
                                          color: Colors.red,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 30),

                            SizedBox(
                              width:
                                  double.infinity, // Make the button full-width
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black, // Button color
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: handleLogin,
                                child: const Text(
                                  'NEXT',
                                  style: TextStyle(
                                    color: Colors.white, // Button text color
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
