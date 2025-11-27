import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class SkeletonLoading extends StatelessWidget {
  const SkeletonLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _buildSkeletonCard(),
            const SizedBox(height: 15),
            _buildSkeletonCard(),
            const SizedBox(height: 15),
            _buildSkeletonCard(),
            const SizedBox(height: 15),
            _buildSkeletonCard(),
            const SizedBox(height: 15),
            _buildSkeletonCard(),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonCard() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12), // Rounded corners
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3), // Softer shadow
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          _buildSkeletonItem(height: 20, width: 150), // Title
          const SizedBox(height: 10),
          // Subtitle
          _buildSkeletonItem(height: 14, width: 100), // Subtitle
          const SizedBox(height: 8),
          // Image Placeholder
          _buildSkeletonItem(
              height: 120, width: double.infinity, borderRadius: 12), // Image
          const SizedBox(height: 10),
          // Additional text
          _buildSkeletonItem(height: 12, width: 200), // Additional text
        ],
      ),
    );
  }

  Widget _buildSkeletonItem({
    required double height,
    required double width,
    double borderRadius = 8,
  }) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[200]!, // Lighter highlight color
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: Colors.grey[300], // Use a distinct grey for better visibility
          borderRadius: BorderRadius.circular(borderRadius), // Rounded corners
        ),
      ),
    );
  }
}
