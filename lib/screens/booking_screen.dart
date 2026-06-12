import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'booking_tracking_screen.dart'; // Import ito para makita ang Tracker

class BookingScreen extends StatefulWidget {
  final Map<String, dynamic> worker; 
  final String category; 
  final String userToken; 

  const BookingScreen({
    Key? key, 
    required this.worker, 
    required this.category,
    required this.userToken,
  }) : super(key: key);

  @override
  _BookingScreenState createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();
  final _hoursController = TextEditingController(text: "1"); 
  
  String selectedDate = "2026-06-13"; 
  String selectedTimeSlot = "09:00";  
  bool isLoading = false; 

  double get workerRate => double.tryParse(widget.worker['rate']?.toString() ?? '350') ?? 350.0;
  double systemFee = 56.0; 

  final List<String> timeSlots = [
    "08:00", "09:00", "10:00", "11:00", 
    "13:00", "14:00", "15:00", "16:00", "17:00"
  ];

  double get calculateTotal {
    int hours = int.tryParse(_hoursController.text) ?? 1;
    return (workerRate * hours) + systemFee;
  }

  // 🔥 UPDATED: Diretso na sa Tracking Screen ang flow
  void _submitBooking() async {
    if (_addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in the service address"), backgroundColor: Colors.redAccent)
      );
      return;
    }

    setState(() => isLoading = true);

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);

    try {
      final int workerId = int.tryParse(widget.worker['id']?.toString() ?? '0') ?? 0;

      final response = await ApiService.createBooking(
        workerId: workerId,
        category: widget.category,
        token: widget.userToken,
      );

      final responseData = jsonDecode(response.body);

      if (!mounted) return;

      if ((response.statusCode == 201 || response.statusCode == 200) && responseData['status'] == true) {
        messenger.showSnackBar(
          SnackBar(
            content: Text('🎉 Success! Nai-book mo na si ${widget.worker['name'] ?? 'Worker'}.'),
            backgroundColor: Colors.green,
          ),
        );

        // Data na ipapasa sa Tracker
        Map<String, dynamic> newBookingData = {
          'id': responseData['booking_id'] ?? '0',
          'worker_name': widget.worker['name'] ?? 'Worker',
          'category': widget.category,
          'price': calculateTotal.toStringAsFixed(0),
          'status': 'Pending',
        };

        await Future.delayed(const Duration(milliseconds: 1000));
        
        if (mounted) {
          // Palitan ang screen para diretsong tracker
          navigator.pushReplacement(
            MaterialPageRoute(
              builder: (context) => BookingTrackingScreen(
                bookingDetails: newBookingData,
                userToken: widget.userToken,
              ),
            ),
          );
        }
      } else {
        String errMsg = responseData['message'] ?? 'Hindi maiproseso ang booking.';
        messenger.showSnackBar(
          SnackBar(content: Text('❌ Error: $errMsg'), backgroundColor: Colors.redAccent),
        );
      }
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('❌ Error: Hindi makakonekta sa server.'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int currentHours = int.tryParse(_hoursController.text) ?? 1;
    double subtotal = workerRate * currentHours;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Book a worker", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 20)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF0D9488)))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Schedule, confirm, done.", style: TextStyle(color: Colors.grey, fontSize: 14)),
                const SizedBox(height: 20),
                const Text("When do you need them?", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                
                const Text("Date", style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(selectedDate, style: const TextStyle(fontSize: 15)),
                      const Icon(Icons.arrow_drop_down, color: Colors.grey),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                const Text("Estimated hours", style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 4),
                TextField(
                  controller: _hoursController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    hintText: "Enter estimated hours",
                  ),
                  onChanged: (value) => setState(() {}),
                ),
                const SizedBox(height: 16),

                const Text("Time slot", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 4.0,
                  children: timeSlots.map((time) {
                    bool isSelected = selectedTimeSlot == time;
                    return ChoiceChip(
                      label: Text(time),
                      selected: isSelected,
                      selectedColor: const Color(0xFF0D9488), 
                      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
                      backgroundColor: Colors.grey.shade100,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      onSelected: (bool selected) => setState(() => selectedTimeSlot = time),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                const Text("Where & what?", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                
                const Text("Service address", style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 4),
                TextField(
                  controller: _addressController,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    hintText: "House #, Street, Barangay, City",
                  ),
                ),
                const SizedBox(height: 16),
                
                const Text("Notes (optional)", style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 4),
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.all(12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    hintText: "Describe the issue or what needs to be done...",
                  ),
                ),
                const SizedBox(height: 24),

                Card(
                  color: Colors.grey.shade50,
                  elevation: 0,
                  shape: RoundedRectangleBorder(side: BorderSide(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(8)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Rate", style: TextStyle(color: Colors.grey)), Text("₱${workerRate.toStringAsFixed(0)}/hr", style: const TextStyle(fontWeight: FontWeight.w500))]),
                        const SizedBox(height: 8),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Hours", style: TextStyle(color: Colors.grey)), Text("x $currentHours", style: const TextStyle(fontWeight: FontWeight.w500))]),
                        const SizedBox(height: 8),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Subtotal", style: TextStyle(color: Colors.grey)), Text("₱${subtotal.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.w500))]),
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                          children: [
                            const Text("Total Price", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), 
                            Text("₱${calculateTotal.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0D9488))),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9488), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    onPressed: _submitBooking,
                    child: Text(
                      "Confirm booking · ₱${calculateTotal.toStringAsFixed(0)}", 
                      style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}