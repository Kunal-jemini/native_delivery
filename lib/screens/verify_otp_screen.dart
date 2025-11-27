import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:native_delivery/screens/dashboard_screen.dart';
import 'package:native_delivery/screens/supervisor_dashboard_screen.dart';
import 'package:native_delivery/services/auth_service.dart';
import 'package:native_delivery/utiils/error_dialog.dart';
import 'package:native_delivery/utiils/loading.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:native_delivery/utiils/user_local_storage.dart';

class VerifyOtpScreen extends StatefulWidget {
  final String phoneNumber;
  final String driverId;

  const VerifyOtpScreen({
    super.key,
    required this.phoneNumber,
    required this.driverId,
  });

  @override
  _VerifyOtpScreenState createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  bool _hasError = false;
  String _errorMessage = '';
  String _otp = ''; // To store the OTP entered by the user

  // Instance of AuthService
  final AuthService _authService = AuthService();
  final UserLocalStorage _userLocalStorage = UserLocalStorage();

  Future<void> handleVerifyOtp() async {
    if (!mounted) return;

    setState(() {
      _hasError = false;
      _errorMessage = '';
    });

    if (_otp.length < 4) {
      _setError('Enter a complete OTP');
      return;
    }

    try {
      Loading.show(context);
      final response = await _authService.verifyOtp(
          widget.phoneNumber, _otp, widget.driverId);
      log(response['success']);

      if (!mounted) return;
      Loading.hide(context);

      if (response['success'] == '0') {
        // log("$response");
        _showErrorDialog(response['text']);
      }
      if (response['success'] == '1') {
        log("yahallo sucess");

        await _userLocalStorage.storeUserData(response['user_info']);

        // Navigate to the correct dashboard based on user role
        if (!mounted) return;
        if (response['user_info']['role'] == '1' ||
            response['user_info']['role'] == '2') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => SupervisorDashboardScreen()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    const DashboardScreen()), // Corrected navigation for supervisor
          );
        }
      }
    } catch (e) {
      log('An Error occurred: $e');
      _showErrorDialog('Internal Server Error!');
    }
  }

  void _setError(String message) {
    setState(() {
      _hasError = true;
      _errorMessage = message;
    });
  }

  // Future<void> _showErrorDialog(String message) async {
  //   Loading.hide(context);
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return ErrorDialog(
  //         message: message,
  //         onConfirm: () {
  //           Navigator.of(context).pop(); // Only close the dialog
  //         },
  //       );
  //     },
  //   );
  // }
  Future<void> _showErrorDialog(String message) async {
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
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo image
                    Image.asset(
                      'assets/logo_png.png',
                      color: Colors.white,
                      height: 120,
                      width: 120,
                    ),
                    const SizedBox(height: 20),
                    // Card for OTP form
                    Card(
                      elevation: 4,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24.0, vertical: 45),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back),
                              onPressed: () {
                                Navigator.pop(context);
                              },
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.7,
                              child: const Text(
                                'OTP VERIFICATION',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),
                            Text(
                              "Enter the OTP sent to \n +91${widget.phoneNumber}",
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 25),
                            // OtpTextField
                            OtpTextField(
                              numberOfFields: 4,
                              keyboardType: TextInputType.number,
                              autoFocus: true,
                              borderColor:
                                  _hasError ? Colors.red : Colors.black,
                              focusedBorderColor: Colors.black,
                              showFieldAsBox: false,
                              onCodeChanged: (String code) {},
                              onSubmit: (String otp) {
                                setState(() {
                                  _otp = otp;
                                });
                              },
                            ),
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
                            const SizedBox(height: 30),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: handleVerifyOtp,
                                child: const Text(
                                  'VERIFY',
                                  style: TextStyle(
                                    color: Colors.white,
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
