import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:skillhub_app/services/api_service.dart';
import 'booking_screen.dart'; // 🚀 IDINAGDAG: Para mabuksan ang Booking Form Screen

class WorkerListScreen extends StatefulWidget {
  final String categoryName;
  final String userToken; 

  const WorkerListScreen({
    super.key, 
    required this.categoryName, 
    required this.userToken, 
  });

  @override
  State<WorkerListScreen> createState() => _WorkerListScreenState();
}

class _WorkerListScreenState extends State<WorkerListScreen> {
  
  // 📝 SHORTCUT: Para gawing maganda sa paningin ng user ang kategorya
  String _getFriendlyName(String name) {
    switch (name.toLowerCase()) {
      case 'plumber': return 'Plumbing';
      case 'electrician': return 'Electrical';
      case 'carpenter': return 'Carpentry';
      case 'cleaner': return 'Cleaning';
      case 'technician': return 'Aircon Repair';
      default: return name;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String readableCategory = _getFriendlyName(widget.categoryName);

    return Scaffold(
      appBar: AppBar(
        title: Text('$readableCategory Workers'), 
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder(
        future: ApiService.getWorkersByCategory(widget.categoryName),
        builder: (context, snapshot) {
          
          // 1. Loading State
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.deepPurple),
            );
          }

          // 2. Connection Error State
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  'Error: Hindi makakonekta sa server pre.\nSiguraduhing naka-run ang "php artisan serve".',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                ),
              ),
            );
          }

          // 3. Success State kapag sumagot ang API
          if (snapshot.hasData) {
            final response = snapshot.data!;
            
            if (response.statusCode == 200) {
              final List<dynamic> workers = jsonDecode(response.body);

              if (workers.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      'Paumanhin, wala pang available na worker sa kategoryang $readableCategory sa database niyo.',
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              // I-display ang listahan ng mga workers
              return ListView.builder(
                padding: const EdgeInsets.all(15.0),
                itemCount: workers.length,
                itemBuilder: (context, index) {
                  final worker = workers[index];
                  
                  final String name = worker['name']?.toString() ?? 'No Name';
                  final String location = worker['location']?.toString() ?? 'Pasig City';
                  final String rating = worker['rating']?.toString() ?? '5.0';
                  final String status = worker['status']?.toString() ?? 'Available';
                  final bool isAvailable = status.toLowerCase() == 'available';

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 25,
                          backgroundColor: Colors.deepPurple.shade100,
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : 'W',
                            style: const TextStyle(
                              fontSize: 20, 
                              fontWeight: FontWeight.bold, 
                              color: Colors.deepPurple
                            ),
                          ),
                        ),
                        title: Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 16),
                                const SizedBox(width: 4),
                                Text(rating),
                                const SizedBox(width: 12),
                                const Icon(Icons.location_on, color: Colors.redAccent, size: 14),
                                const SizedBox(width: 4),
                                Text(location),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: isAvailable ? Colors.green.shade50 : Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  color: isAvailable ? Colors.green : Colors.orange,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                        trailing: ElevatedButton(
                          // Kapag available, lilipat na sa BookingScreen dala ang data kasama ang userToken
                          onPressed: isAvailable
                              ? () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => BookingScreen(
                                        worker: worker,
                                        category: widget.categoryName,
                                        userToken: widget.userToken, // 🚀 IPINASA NA NATIN NG TAMA DITO PRE!
                                      ),
                                    ),
                                  );
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: const Text('Book', style: TextStyle(fontSize: 12)),
                        ),
                      ),
                    ),
                  );
                },
              );
            } else {
              return Center(
                child: Text('Server error: HTTP ${response.statusCode}'),
              );
            }
          }

          return const Center(child: Text('May problema sa pag-load ng data.'));
        },
      ),
    );
  }
}