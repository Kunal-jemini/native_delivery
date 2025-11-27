import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrderDateFilterModel extends StatefulWidget {
  final Function(DateTime) onDateSelected;
  final DateTime initialDate;

  const OrderDateFilterModel({
    super.key,
    required this.onDateSelected,
    required this.initialDate,
  });

  @override
  State<OrderDateFilterModel> createState() => _OrderDateFilterModelState();
}

class _OrderDateFilterModelState extends State<OrderDateFilterModel> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate =
        widget.initialDate; // Initialize with the provided initialDate
  }

  void _showDatePicker(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(), // Restrict future dates
    );
    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate; // Update _selectedDate with the picked date
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey[300], // Light grey background
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: const Text(
              'FILTER BY DATE',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black, // Black text for contrast
              ),
              textAlign: TextAlign.center, // Centered text
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => _showDatePicker(context),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    DateFormat('dd MMM, yyyy').format(_selectedDate),
                    style: const TextStyle(fontSize: 16),
                  ),
                  const Icon(Icons.calendar_today),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Cancel action
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey, // Grey color for Cancel
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                        color: Colors.white), // White text for visibility
                  ),
                ),
              ),
              const SizedBox(width: 16), // Space between buttons
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    widget.onDateSelected(_selectedDate);
                    Navigator.pop(context); // Apply action
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        Colors.black, // Black color for Apply Filter
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: const Text(
                    'Apply Filter',
                    style: TextStyle(
                        color: Colors.white), // White text for visibility
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
