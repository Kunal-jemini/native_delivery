import 'package:flutter/material.dart';
import 'package:native_delivery/widgets/bottom_nav.dart';

class CashCollectionScreen extends StatelessWidget {
  const CashCollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock variable to represent cash collection status
    const bool cashCollection = false;
    const double cashCollected = 1500.0; // Example amount collected

    return Scaffold(
      appBar: _buildAppBar(),
      body: const Center(
        child: cashCollection
            ? CashCollectionDetails(cashCollected: cashCollected)
            : NoCashCollection(),
      ),
      bottomNavigationBar: const BottomNav(
        selectedIndex: 2,
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.black,
      title: const Text(
        "TODAY CASH COLLECTION",
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class CashCollectionDetails extends StatelessWidget {
  final double cashCollected;

  const CashCollectionDetails({super.key, required this.cashCollected});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.attach_money,
          size: 50,
          color: Colors.green,
        ),
        const SizedBox(height: 20),
        const Text(
          'Total Cash Collected:',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          '\$${cashCollected.toStringAsFixed(2)}',
          style: const TextStyle(fontSize: 32, color: Colors.black54),
        ),
      ],
    );
  }
}

class NoCashCollection extends StatelessWidget {
  const NoCashCollection({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.money_off,
          size: 80,
          color: Colors.grey,
        ),
        SizedBox(height: 20),
        Text(
          'You have no cash collection requests.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
