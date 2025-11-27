import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart'; // Importing HugeIcons package
import 'package:native_delivery/widgets/bottom_nav.dart';

class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildComingSoonBody(),
      bottomNavigationBar: const BottomNav(
        selectedIndex: 2, // Update this index according to your navigation
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.black,
      title: const Text(
        "COMING SOON",
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildComingSoonBody() {
    return Container(
      width: double.infinity,
      color: Colors.white, // White background
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            HugeIcons
                .strokeRoundedHourglass, // Using colored hourglass icon from HugeIcons
            size: 100,
            color: Colors.grey, // Set your preferred color for the icon
          ),
          SizedBox(height: 20),
          Text(
            'Coming Soon',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'We are working on something amazing.\nStay tuned!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
