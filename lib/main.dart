import 'dart:developer';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import Riverpod
import 'package:flutter/material.dart';
import 'package:native_delivery/utiils/check_location_permission.dart';
import 'package:native_delivery/utiils/user_local_storage.dart';
import './screens/login_screen.dart';
import './screens/dashboard_screen.dart';
import './screens/supervisor_dashboard_screen.dart'; // SuperAdmin dashboard

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MyApp())); // Wrap with ProviderScope
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          fontFamily: 'Montserrat', scaffoldBackgroundColor: Colors.white),
      home: const SplashScreen(), // Use SplashScreen to handle async logic
    );
  }
}

// New SplashScreen widget to handle the async logic and navigation properly
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // _checkLoginStatus();
    Future.delayed(const Duration(seconds: 3), () {
      // _checkPermissionsAndLoginStatus();
      _checkLoginStatus();
    });
  }

  // Future<void> _checkPermissionsAndLoginStatus() async {
  //   // Check both location and camera permissions
  //   bool isLocationGranted = await isLocationPermissionEnabled();
  //   bool isCameraGranted = await isCameraEnabled();

  //   // If both permissions are granted, proceed to login status check
  //   if (isLocationGranted && isCameraGranted) {
  //     await _checkLoginStatus();
  //   } else {
  //     log('Permissions not granted: Location - $isLocationGranted, Camera - $isCameraGranted');
  //   }
  // }

  Future<void> _checkLoginStatus() async {
    final UserLocalStorage userLocalStorage = UserLocalStorage();

    try {
      final userData = await userLocalStorage.getUserData();
      log('userData------> $userData');

      // Check if user data is found
      if (userData != null) {
        final role = userData['role'];

        log('role---> ${role}');

        // Navigate based on user role
        if (role == '1') {
          // SuperAdmin (role 1)
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const SupervisorDashboardScreen(),
            ),
          );
        } else {
          // Regular user (any other role)
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => DashboardScreen()),
          );
        }
        return; // Return to avoid falling back to login screen
      }
    } catch (e) {
      log('Error checking login status: $e');
    }

    // If no user data is found or an error occurs, navigate to LoginScreen
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const SizedBox(height: 100), // Top padding for positioning GIF
          Center(
            child: Image.asset(
              'assets/gif_logo.gif',
              width: 100,
              height: 100,
            ),
          ),
          const Spacer(), // Spacer to push the logo down from center
          Center(
            child: Image.asset(
              'assets/logo_name.png',
              width: 150,
              height: 150,
            ),
          ),
          const Spacer(),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              color: Colors.white,
              child: Image.asset(
                'assets/splash_image.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
