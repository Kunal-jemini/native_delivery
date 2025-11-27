import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:native_delivery/screens/cash_collection_scree.dart';
import 'package:native_delivery/screens/coming_soon_screen.dart';
import 'package:native_delivery/screens/dashboard_screen.dart';
import 'package:native_delivery/screens/order_screen.dart';
import 'package:native_delivery/screens/profile_screen.dart';

class BottomNav extends StatefulWidget {
  final int selectedIndex; // Current selected index passed from parent screen

  const BottomNav({Key? key, required this.selectedIndex}) : super(key: key);

  @override
  _BottomNavState createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.selectedIndex; // Initialize with the passed index
  }

  void _onItemTapped(int index) {
    if (_selectedIndex != index) {
      // Only navigate if the selected index is different
      setState(() {
        _selectedIndex = index; // Update the selected index
      });
      switch (index) {
        case 0:
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DashboardScreen()),
          );
          break;
        case 1:
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const OrderScreen()),
          );
          break;
        case 2:
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ComingSoonScreen()),
          );
          break;
        case 3:
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProfileScreen()),
          );
          break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      items: const <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: Icon(Ionicons.home_outline),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Ionicons.list),
          label: 'Orders',
        ),
        BottomNavigationBarItem(
          icon: Icon(Ionicons.time_outline),
          label: 'Coming Soon',
        ),
        BottomNavigationBarItem(
          icon: Icon(Ionicons.person_outline),
          label: 'Profile',
        ),
      ],
      currentIndex: _selectedIndex, // Set the current selected index
      selectedItemColor: Colors.black, // Color for selected item
      unselectedItemColor: Colors.grey, // Color for unselected items
      backgroundColor: Colors.white, // Background color of the bottom bar
      type: BottomNavigationBarType
          .fixed, // To keep all items in a fixed position
      onTap: _onItemTapped, // Handle item tap
      elevation: 5, // Add elevation for shadow effect
    );
  }
}
