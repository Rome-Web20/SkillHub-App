import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Para sa logout clear logic pre
import 'package:skillhub_app/screens/worker_list_screen.dart'; // In-import natin ang ginawa nating listahan
import 'package:skillhub_app/screens/login_screen.dart'; // Para sa pagbabalik pagkatapos mag-logout

class HomeScreen extends StatelessWidget {
  final String userName;
  final String userToken; // 🚀 TARGET LOCK: Idinagdag natin ito para saluhin ang token ng naka-login

  const HomeScreen({
    super.key, 
    required this.userName,
    required this.userToken, // Required na rin ito pre para may maipasa sa listahan
  });

  @override
  Widget build(BuildContext context) {
    // 📝 NAITAMA NA PRE: Tugma na ang 'name' sa ENUM ng database mo!
    // Ginamit natin ang 'displayName' para maganda pa rin tingnan sa app dashboard.
    final List<Map<String, dynamic>> categories = [
      {'name': 'plumber', 'icon': Icons.plumbing, 'color': Colors.blue, 'displayName': 'Plumbing'},
      {'name': 'electrician', 'icon': Icons.flash_on, 'color': Colors.amber, 'displayName': 'Electrical'},
      {'name': 'carpenter', 'icon': Icons.handyman, 'color': Colors.orange, 'displayName': 'Carpentry'},
      {'name': 'cleaner', 'icon': Icons.cleaning_services, 'color': Colors.green, 'displayName': 'Cleaning'},
      {'name': 'technician', 'icon': Icons.ac_unit, 'color': Colors.cyan, 'displayName': 'Aircon Repair'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('SkillHub Dashboard'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              // 📝 NAITAMA NA: Linisin ang notebook ng phone para burahin ang token at session
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.clear();

              if (context.mounted) {
                // Ibalik si user sa Login Screen at burahin ang history ng navigation para hindi maka-back
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            Text(
              'Mabuhay, $userName! 👋',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Text(
              'Anong serbisyo ang kailangan mo ngayon?',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 25),

            // Promo o Advertisement Banner Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade50,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.deepPurple.shade100),
              ),
              child: const Row(
                children: [
                  Icon(Icons.gpp_good, size: 40, color: Colors.deepPurple),
                  SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Verified Workers Only',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.deepPurple),
                        ),
                        Text(
                          'Lahat ng skilled workers ay dumaan sa background check para sa iyong kaligtasan.',
                          style: TextStyle(fontSize: 13, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // Service Categories Label
            const Text(
              'Service Categories',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),

            // GridView para sa mga Kategorya
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // Dalawang column
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1.3,
              ),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return InkWell(
                  onTap: () {
                    // 🚀 TARGET LOCK: Ipinapasa na natin ang 'name' (e.g. "plumber") para tumugma sa Laravel query!
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WorkerListScreen(
                          categoryName: category['name'], 
                          userToken: userToken, // Selyado ang pasa ng token dito pre!
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          spreadRadius: 1,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          backgroundColor: category['color'].withOpacity(0.1),
                          child: Icon(category['icon'], color: category['color']),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          category['displayName'], // 🔥 UI UPDATE: Ito ang makikita ng user (e.g. Plumbing)
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}