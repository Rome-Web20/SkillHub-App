import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:skillhub_app/services/api_service.dart';

class WorkerListScreen extends StatefulWidget {
  final String categoryName;
  final String userToken; // 🚀 IDINAGDAG NATIN ITO PARA MAIPASA KAY LARAVEL SANCTUM

  const WorkerListScreen({
    super.key, 
    required this.categoryName, 
    required this.userToken, // Required na rin ito pre
  });

  @override
  State<WorkerListScreen> createState() => _WorkerListScreenState();
}

class _WorkerListScreenState extends State<WorkerListScreen> {
  // Idinagdag natin ito para bantayan kung aling worker card ang kasalukuyang naglo-load pagkapindot ng Book
  int? loadingWorkerId; 

  // 📝 SHORTCUT: Para gawing maganda sa paningin ng user ang kategorya kahit "plumber" ang dumaan sa API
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

  // 🚀 ACTION FUNCTION: IMPLEMENTASYON NG SARIWANG MESSENGER STATE PARA IWAS CRASH AT STUCK
  void _processBooking(BuildContext context, int workerId, String workerName) async {
    // 🔥 TARGET LOCK 1: Kuhanin agad ang messenger habang garantisadong buhay at valid ang context!
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    
    // 🔥 TARGET LOCK 2: I-save din ang navigator state nang maaga para ligtas gamitin kahit pagkatapos ng await delays
    final NavigatorState navigator = Navigator.of(context);

    setState(() {
      loadingWorkerId = workerId; // Simulan ang loading animation para sa worker na ito
    });

    try {
      final response = await ApiService.createBooking(
        workerId: workerId,
        category: widget.categoryName,
        token: widget.userToken,
      );

      final responseData = jsonDecode(response.body);

      // 🔥 LIGTAS CHECK 1: Kung umalis na ang user sa screen habang naghihintay sa server
      if (!mounted) return;

      if ((response.statusCode == 201 || response.statusCode == 200) && responseData['status'] == true) {
        
        // Gagamitin na natin ang ligtas na messenger variable sa halip na context.showSnackBar
        messenger.showSnackBar(
          SnackBar(
            content: Text('🎉 Tagumpay! Nai-book mo na si $workerName para sa ${_getFriendlyName(widget.categoryName)}.'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2), // Mananatili ng 2 segundo ang alert
          ),
        );

        // Maghihintay muna tayo ng 1.5 segundo para siguradong nabasa ng user bago lumipat ang screen
        await Future.delayed(const Duration(milliseconds: 1500));

        if (mounted) {
          navigator.pop(); // Ligtas na pag-pop gamit ang pre-saved navigator state
        }
        
        // 🔥 CRITICAL FIX: Mag-return agad para tapusin ang function at hinding-hindi na tumalon sa catch (e)
        return;

      } else {
        // FAILED: May problema sa request or validation mula sa Laravel
        String errMsg = responseData['message'] ?? 'Hindi maiproseso ang booking.';
        messenger.showSnackBar(
          SnackBar(
            content: Text('❌ Error: $errMsg'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      // 🔥 LIGTAS CHECK 2: Kahit mag-timeout ang server o magka-error ang network, dito lang ito sasandal
      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(
          content: Text('❌ Error: Hindi makakonekta sa server pre. Paki-check ang XAMPP/Network.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      // 🔥 CRITICAL FIX: Pinapatay natin ang loader sa dulo para hindi mag-stuck up na umiikot lang sa emulator
      if (mounted) {
        setState(() {
          loadingWorkerId = null; // Patayin ang loading animation sa dulo
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String readableCategory = _getFriendlyName(widget.categoryName);

    return Scaffold(
      appBar: AppBar(
        title: Text('$readableCategory Workers'), // Magiging "Plumbing Workers" pa rin pre
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder(
        // 🔥 TARGET LOCK: Ipinapasa ang "plumber" papunta sa Laravel Controller query mo
        future: ApiService.getWorkersByCategory(widget.categoryName),
        builder: (context, snapshot) {
          
          // 1. Loading State habang naghihintay sa Laravel
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.deepPurple),
            );
          }

          // 2. Connection Error State (XAMPP/Laravel Offline)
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

              // Kung walang nahanap na rows o walang available sa database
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

              // Kung may nahanap na rows, i-display na gamit ang ListView
              return ListView.builder(
                padding: const EdgeInsets.all(15.0),
                itemCount: workers.length,
                itemBuilder: (context, index) {
                  final worker = workers[index];
                  
                  // Safe mapping kasama ang totoong ID mula sa database
                  final int workerId = int.tryParse(worker['id']?.toString() ?? '0') ?? 0;
                  final String name = worker['name']?.toString() ?? 'No Name';
                  final String location = worker['location']?.toString() ?? 'Pasig City';
                  final String rating = worker['rating']?.toString() ?? '5.0';
                  final String status = worker['status']?.toString() ?? 'Available';
                  final bool isAvailable = status.toLowerCase() == 'available';
                  final bool isThisCardLoading = loadingWorkerId == workerId;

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
                          onPressed: (isAvailable && !isThisCardLoading)
                              ? () => _processBooking(context, workerId, name)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: isThisCardLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Book', style: TextStyle(fontSize: 12)),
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