import 'dart:convert';
import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:native_delivery/models/admin_dashboard_model.dart';
import 'package:native_delivery/services/admin_dashboard_service.dart';

class AdminDashboardState {
  final AdminDashboardResponse? adminData;
  final bool isLoading;
  final String? error;

  AdminDashboardState({this.adminData, this.isLoading = false, this.error});

  AdminDashboardState copyWith({
    AdminDashboardResponse? adminData,
    bool? isLoading,
    String? error,
  }) {
    return AdminDashboardState(
      adminData: adminData ?? this.adminData,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

// Notifier for managing adminData
class AdminDashboardNotifier extends StateNotifier<AdminDashboardState> {
  AdminDashboardNotifier() : super(AdminDashboardState(isLoading: true));

  Future<void> fetchAdminDashboardData() async {
    final adminDashboardService = AdminDashboardService();

    try {
      final response = await adminDashboardService.adminDashboardData();

      if (response.statusCode == 200) {
        final adminData =
            AdminDashboardResponse.fromJson(json.decode(response.body));

        state =
            state.copyWith(isLoading: false, adminData: adminData, error: null);
      }
    } catch (err) {
      state = state.copyWith(isLoading: false, error: err.toString());
      log('Error while fetching the admin dashboard data');
    }
  }
}

// Provider for accessing the notifier
final adminDashboardNotifierProvider =
    StateNotifierProvider<AdminDashboardNotifier, AdminDashboardState>(
  (ref) => AdminDashboardNotifier(),
);
