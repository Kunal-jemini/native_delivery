import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:native_delivery/providers/admin_dashboard_provider.dart';
import 'package:native_delivery/screens/dashboard_screen.dart';
import 'package:native_delivery/utiils/confirm_dialog.dart';
import 'package:native_delivery/utiils/logout.dart';
import 'package:native_delivery/utiils/user_local_storage.dart';

class SupervisorDashboardScreen extends ConsumerStatefulWidget {
  const SupervisorDashboardScreen({super.key});

  @override
  ConsumerState<SupervisorDashboardScreen> createState() =>
      _SupervisorDashboardScreenState();
}

class _SupervisorDashboardScreenState
    extends ConsumerState<SupervisorDashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch admin dashboard data when the screen is initialized
    ref.read(adminDashboardNotifierProvider.notifier).fetchAdminDashboardData();
  }

  Future<void> _showExitDialog() async {
    Completer<bool> exitCompleter = Completer<bool>();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return ConfirmDialog(
          title: 'EXIT',
          message: 'Do you want to exit?',
          confirmText: "Yes",
          cancelText: "Cancel",
          onCancel: () {
            exitCompleter.complete(false); // Complete with false if canceled
            Navigator.of(context).pop();
          },
          onConfirm: () async {
            exitCompleter.complete(true); // Complete with true if confirmed
            Navigator.of(context).pop();
          },
        );
      },
    );

    // Wait for the user's decision
    bool exitApp = await exitCompleter.future;

    if (exitApp == true) {
      if (Platform.isAndroid) {
        SystemNavigator.pop(); // For Android, closes the app
      } else if (Platform.isIOS) {
        exit(0); // For iOS, closes the app
      }
    }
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
            await logoutSuperVisor(context, ref);
          },
        );
      },
    );
  }

  void _logginAsDeliveryBoy(String name, String deliveryBoyId) async {
    final userLocalStorage = UserLocalStorage();

    // Step 1: Retrieve existing user data
    Map<String, dynamic>? existingUserData =
        await userLocalStorage.getUserData();

    // Step 2: Update the necessary fields with the selected user data
    if (existingUserData != null) {
      existingUserData['parent_db_id'] = existingUserData['id'];
      existingUserData['parent_db_role'] = existingUserData['role'];
      existingUserData['id'] = deliveryBoyId;
      existingUserData['db_name'] = name;
      existingUserData['role'] = '0';

      // Store the updated user data
      await userLocalStorage.storeUserData(existingUserData);

      // log('Logged in as delivery boy: $name');

      // Show a success message
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logged in as delivery boy: $name')),
      );

      // Navigate to the DashboardScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DashboardScreen()),
      );
    } else {
      // Optionally handle the case where no user data is found
      log('No existing user data found.');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No existing user data found.')),
      );
    }
  }

  Future<void> _refreshDashboardData() async {
    await ref
        .read(adminDashboardNotifierProvider.notifier)
        .fetchAdminDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    // Listen to the provider state
    final adminDashboardState = ref.watch(adminDashboardNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          "SUPERVISOR DASHBOARD",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.black,
        actions: [
          IconButton(
            onPressed: () {
              _showLogoutConfirmationDialog(
                  context); // Pass the ref to the Logout function
            },
            icon: const Icon(Icons.logout),
            color: Colors.redAccent,
          )
        ],
      ),
      backgroundColor: Colors.white,
      body: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) {
              return;
            } else {
              _showExitDialog();
            }
          },
          child: _buildContent()),
    );
  }

  Widget _buildContent() {
    final adminDashboardState = ref.watch(adminDashboardNotifierProvider);

    if (adminDashboardState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: adminDashboardState.adminData?.child.isNotEmpty == true
          ? RefreshIndicator(
              color: Colors.black,
              onRefresh: _refreshDashboardData,
              child: ListView.builder(
                itemCount: adminDashboardState.adminData!.child.length,
                itemBuilder: (context, index) {
                  final userData = adminDashboardState.adminData!.child[index];
                  return GestureDetector(
                    // onTap: () =>
                    //     _logginAsDeliveryBoy(userData.name, userData.dbId),
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: Colors.grey.shade300,
                          width: 1.0,
                        ),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      color: Colors.grey[50],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 12.0, horizontal: 16.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left column for route, name, and collection status
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Route on top (highlighted)
                                  Text(
                                    userData.routeName,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  // Name below route
                                  Text(
                                    userData.name,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.normal,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  // Collection status below name
                                  Row(
                                    children: [
                                      const Text(
                                        "Collection : ",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      _buildCollectionStatusIcon(
                                          userData.collectionOrder),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  // Distance below pending/total
                                  Text(
                                    "Distance : ${userData.distance} km",
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Right column for pending/total and distance
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                //  _buildCircularProgress(
                                //   userData.totalNormalMilkOrder,
                                //   userData.totalPendingNormalMilkOrder,
                                // ),
                                // const SizedBox(
                                //     height:
                                //         4),
                                const Text(
                                  "Delivery Status",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(
                                  height: 4,
                                ),
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: userData
                                            .totalPendingNormalMilkOrder,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.red, // Pending in red
                                        ),
                                      ),
                                      const TextSpan(
                                        text: " / ",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors
                                              .black, // Separator in black
                                        ),
                                      ),
                                      TextSpan(
                                        text: userData.totalNormalMilkOrder,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black, // Total in black
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(
                                    height: 4), // Add spacing before the button

                                Text(
                                  "OTP : ${userData.otp}",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                // Circular button with login icon
                                ElevatedButton(
                                  onPressed: () => _logginAsDeliveryBoy(
                                      userData.name, userData.dbId),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        Colors.green, // Button color
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    'Log in as DB',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            )
          : const Center(
              child: Text(
                "No data available",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Text(
            "$label: ",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

// Circular Progress Indicator for delivery performance
  Widget _buildCircularProgress(String totalOrders, String pendingOrders) {
    int totalOrder = int.tryParse(totalOrders.toString()) ?? 0;
    int pendingOrder = int.tryParse(pendingOrders.toString()) ?? 0;

    double percentValue = totalOrder > 0
        ? (1 - (pendingOrder / totalOrder)) // Normalize percent to 0.0-1.0
        : 0;

    String percentText = (percentValue * 100).toStringAsFixed(1);

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          height: 100,
          width: 100,
          child: CircularProgressIndicator(
            value: percentValue,
            strokeWidth: 4,
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
          ),
        ),
        _buildCircularProgressText(percentText),
      ],
    );
  }

  Widget _buildCircularProgressText(String percent) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "$percent%", // Show percentage as text
          style: const TextStyle(
            color: Colors.greenAccent,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          "Delivery\nPerformance",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.grey,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

// Icon for collection status
  Widget _buildCollectionStatusIcon(int collectionOrder) {
    bool collected = collectionOrder == 1;
    // log("collection:$collectionOrder , $collected");
    return Icon(
      collected ? Icons.check : Icons.cancel_outlined,
      color: collected ? Colors.green : Colors.red,
      size: 30,
    );
  }
}
