import 'package:flutter/material.dart';

class Loading extends StatelessWidget {
  const Loading({super.key});

  // This method triggers the showDialog directly
  static void show(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissing the dialog
      builder: (BuildContext context) {
        return const Loading(); // Returns the loading widget
      },
    );
  }

  // This method closes the dialog
  static void hide(BuildContext context) {
    Navigator.of(context).pop(); // Closes the dialog
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white, // White background for the content
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Image.asset(
          'assets/gif_logo.gif', // Path to your GIF image
          width: 60, // Adjust the size as needed
          height: 60,
        ),
      ),
    );
  }
}
