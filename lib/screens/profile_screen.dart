import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:native_delivery/providers/collect_order_provider.dart';
import 'package:native_delivery/providers/order_list_provider.dart';
import 'package:native_delivery/screens/login_screen.dart';
import 'package:native_delivery/screens/supervisor_dashboard_screen.dart';
import 'package:native_delivery/utiils/confirm_dialog.dart';
import 'package:native_delivery/utiils/dashboard_local_storage.dart';
import 'package:native_delivery/utiils/order_sync_local_storage.dart';
import 'package:native_delivery/widgets/bottom_nav.dart';
import 'package:native_delivery/utiils/user_local_storage.dart'; // Import UserLocalStorage

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    final userLocalStorage = UserLocalStorage();
    _userData = await userLocalStorage.getUserData();
    setState(() {}); // Update the UI after fetching user data
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _buildProfileDetails(),
      ),
      bottomNavigationBar: const BottomNav(
        selectedIndex: 3,
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.black,
      title: const Text(
        'PROFILE',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
      actions: [_buildLogoutButton(context)],
    );
  }

  TextButton _buildLogoutButton(BuildContext context) {
    return TextButton.icon(
      onPressed: () {
        _showLogoutConfirmationDialog(context);
      },
      icon: const Icon(Icons.logout, color: Colors.redAccent),
      label: const Text(
        'Logout',
        style: TextStyle(color: Colors.redAccent),
      ),
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return ConfirmDialog(
          title: 'LOGOUT',
          message: 'Are you sure you want to logout?',
          confirmText: "Yes",
          cancelText: "Cancel",
          onCancel: () {
            Navigator.of(context).pop(); // Close the dialog
          },
          onConfirm: () async {
            Navigator.of(context).pop(); // Close the dialog
            await _logoutUser(context);
          },
        );
      },
    );
  }

  Future<void> _logoutUser(BuildContext context) async {
    log('User logged out');

    // Clear local storage

    final UserLocalStorage userLocalStorage = UserLocalStorage();
    final OrderSyncLocalStorage orderSyncLocalStorage = OrderSyncLocalStorage();
    final DashboardLocalStorage dashboardLocalStorage = DashboardLocalStorage();

    // Logic to check if user is supervisor or delivery boy.
    if (_userData?['parent_db_id'] != null) {
      String adminId = _userData?['parent_db_id'];
      _userData?['role'] = _userData?['parent_db_role'];
      _userData?['id'] = adminId;
      await userLocalStorage.storeUserData(_userData!);
      log("userData: $_userData");
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
            builder: (context) => const SupervisorDashboardScreen()),
        (route) => false,
      );
    } else {
      await userLocalStorage.clearUserData();
      // Navigate to login screen
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
    await orderSyncLocalStorage.clearOrderData();
    await dashboardLocalStorage.clearDashboardData();

    // Clear and reset Riverpod states
    ref.invalidate(collectOrderNotifierProvider);
    ref.invalidate(orderListNotifierProvider);
  }

  Widget _buildProfileDetails() {
    if (_userData == null) {
      return const Center(
          child: CircularProgressIndicator()); // Or any loading widget
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildProfileDetail(
          icon: Ionicons.person_outline,
          title: 'Your Name',
          detail: _userData!['name']?.isNotEmpty == true
              ? _userData!['name']
              : 'Not added',
        ),
        const SizedBox(height: 20),
        _buildProfileDetail(
          icon: Icons.phone_outlined,
          title: 'Phone Number',
          detail: _userData!['phone_number']?.isNotEmpty == true
              ? _userData!['phone_number']
              : 'Not added',
        ),
        const SizedBox(height: 20),
        _buildProfileDetail(
          icon: Ionicons.mail_outline,
          title: 'Email',
          detail: _userData!['email_address']?.isNotEmpty == true
              ? _userData!['email_address']
              : 'Not added',
        ),
        const SizedBox(height: 20),
        _buildProfileDetail(
          icon: Ionicons.car_outline,
          title: 'Vehicle Number',
          detail: _userData!['vehicle_number']?.isNotEmpty == true
              ? _userData!['vehicle_number']
              : 'Not added',
        ),
        const SizedBox(height: 20),
        if (_userData != null && _userData!.containsKey('db_name'))
          _buildProfileDetail(
            icon: Ionicons.people_outline,
            title: 'Logged in as',
            detail: _userData!['db_name']?.isNotEmpty == true
                ? _userData!['db_name']
                : 'Not added',
          ),
      ],
    );
  }

  Widget _buildProfileDetail({
    required IconData icon,
    required String title,
    required String detail,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.shade300,
            width: 1.0,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 30,
            color: Colors.black54,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black54,
                  ),
                ),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
