import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class BookingTrackingScreen extends StatefulWidget {
  final Map<String, dynamic> bookingDetails;
  final String userToken;

  const BookingTrackingScreen({Key? key, required this.bookingDetails, required this.userToken}) : super(key: key);

  @override
  State<BookingTrackingScreen> createState() => _BookingTrackingScreenState();
}

class _BookingTrackingScreenState extends State<BookingTrackingScreen> {
  late Map<String, dynamic> _currentBooking;
  String _status = "Pending";
  bool _isConfirming = false;

  @override
  void initState() {
    super.initState();
    _currentBooking = widget.bookingDetails;
    _status = _currentBooking['status']?.toString() ?? 'Pending';
  }

  // 🚀 DEMO CONTROL: Pindutin ito sa app para mag-move sa next status
  void _nextStep() {
    setState(() {
      if (_status == "Pending") _status = "Accepted";
      else if (_status == "Accepted") _status = "On The Way";
      else if (_status == "On The Way") _status = "Arrived";
      else if (_status == "Arrived") _status = "In Progress";
      else if (_status == "In Progress") _status = "Completed";
    });
  }

  void _confirmCompletion() async {
    setState(() => _isConfirming = true);
    // Simulating API success for demo
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      setState(() {
        _status = "Client Confirmed";
        _isConfirming = false;
      });
      _showRatingDialog();
    }
  }

  void _showRatingDialog() {
    int selectedStars = 5;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Center(child: Text("Rate the Service")),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) => IconButton(
                  icon: Icon(index < selectedStars ? Icons.star : Icons.star_border, color: Colors.amber, size: 32),
                  onPressed: () => setDialogState(() => selectedStars = index + 1),
                )),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text("Submit", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D9488))),
            )
          ],
        ),
      ),
    );
  }

  int _getStatusStep(String currentStatus) {
    String status = currentStatus.trim().toLowerCase();
    if (status == 'pending') return 1;
    if (status == 'accepted') return 2;
    if (status == 'on the way' || status == 'otw') return 3;
    if (status == 'arrived') return 4;
    if (status == 'in progress' || status == 'ongoing') return 5;
    if (status == 'completed') return 6;
    if (status == 'client confirmed') return 7;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    int currentStep = _getStatusStep(_status);
    final String workerName = _currentBooking['worker_name']?.toString() ?? 'Worker';
    final String category = _currentBooking['category']?.toString() ?? 'Service';
    final String price = _currentBooking['price']?.toString() ?? '0';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Live Job Tracker", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          // ITO ANG BUTTON PARA SA DEMO
          TextButton(
            onPressed: _nextStep,
            child: const Text("Next (Demo)", style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const CircleAvatar(backgroundColor: Color(0xFF0D9488), child: Icon(Icons.person, color: Colors.white)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(workerName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(category, style: const TextStyle(color: Colors.grey)),
                  ])),
                  Text("₱$price", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D9488))),
                ],
              ),
            ),
            const SizedBox(height: 30),
            _buildTrackingTile(1 <= currentStep, "Booking Submitted", "Waiting for response", 1 == currentStep),
            _buildTrackingLine(2 <= currentStep),
            _buildTrackingTile(2 <= currentStep, "Worker Accepted", "Booking accepted", 2 == currentStep),
            _buildTrackingLine(3 <= currentStep),
            _buildTrackingTile(3 <= currentStep, "Worker On The Way", "Traveling to you", 3 == currentStep),
            _buildTrackingLine(4 <= currentStep),
            _buildTrackingTile(4 <= currentStep, "Worker Arrived", "Worker is here", 4 == currentStep),
            _buildTrackingLine(5 <= currentStep),
            _buildTrackingTile(5 <= currentStep, "Service In Progress", "Performing service", 5 == currentStep),
            _buildTrackingLine(6 <= currentStep),
            _buildTrackingTile(6 <= currentStep, "Service Completed", "Finished", 6 == currentStep),
            _buildTrackingLine(7 <= currentStep),
            _buildTrackingTile(7 <= currentStep, "Client Confirmed", "Done", 7 == currentStep),
            const SizedBox(height: 30),
            if (_status == 'Completed')
              SizedBox(
                width: double.infinity, height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9488)),
                  onPressed: _isConfirming ? null : _confirmCompletion,
                  child: const Text("Confirm Job Completion", style: TextStyle(color: Colors.white)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackingTile(bool isDone, String title, String subtitle, bool isCurrent) {
    return Row(children: [
      Icon(isDone ? Icons.check_circle : Icons.radio_button_unchecked, color: isCurrent ? const Color(0xFF0D9488) : (isDone ? Colors.green : Colors.grey.shade300)),
      const SizedBox(width: 16),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(fontWeight: isCurrent || isDone ? FontWeight.bold : FontWeight.normal)),
        Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ]),
    ]);
  }

  Widget _buildTrackingLine(bool isDone) {
    return Container(margin: const EdgeInsets.only(left: 11), width: 2, height: 25, color: isDone ? Colors.green : Colors.grey.shade200);
  }
}