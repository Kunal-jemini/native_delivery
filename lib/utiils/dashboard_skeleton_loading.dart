import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class DashboardSkeletonLoading extends StatelessWidget {
  const DashboardSkeletonLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.grey[200], // Light background to enhance visibility
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: ListView(
          children: [
            // Top circular avatar
            _buildShimmerHeader(),
            const SizedBox(height: 20),
            // Title row
            _buildShimmerRectangle(height: 70, width: 250),
            const SizedBox(height: 8),
            // Subtitle row
            _buildShimmerRectangle(height: 40, width: 180),
            const SizedBox(height: 16),

            _buildShimmerRowCards(),

            const SizedBox(height: 16),

            // First body row
            _buildShimmerRectangle(height: 30, width: double.infinity),
            const SizedBox(height: 8),
            // Second body row
            _buildShimmerRectangle(height: 40, width: double.infinity),
            const SizedBox(height: 8),
            // Third body row
            _buildShimmerRectangle(height: 50, width: double.infinity),
            const SizedBox(height: 20),
            // Additional body rows
            for (int i = 0; i < 4; i++) ...[
              _buildShimmerRectangle(height: 60, width: double.infinity),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          children: [
            _buildShimmerRectangle(height: 30, width: 200),
            const SizedBox(
              height: 10,
            ),
            _buildShimmerRectangle(height: 20, width: 200),
          ],
        ),
        _buildShimmerAvatar(),
      ],
    );
  }

  Widget _buildShimmerAvatar() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: const CircleAvatar(
        radius: 50, // Adjusted for a larger avatar
        backgroundColor: Colors.white,
      ),
    );
  }

  Widget _buildShimmerRowCards() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildShimmerRectangle(height: 90, width: 150),
        _buildShimmerRectangle(height: 90, width: 150),
      ],
    );
  }

  Widget _buildShimmerRectangle(
      {required double height, required double width}) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4), // Increased border radius
        ),
      ),
    );
  }
}
