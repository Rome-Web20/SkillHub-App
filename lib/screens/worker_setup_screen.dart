import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:skillhub_app/services/api_service.dart'; // Tiyaking tama ang path ng ApiService mo pre

class WorkerSetupScreen extends StatefulWidget {
  final String userToken; // Kailangan natin ang token na nakuha nung nag-login/register siya

  const WorkerSetupScreen({super.key, required this.userToken});

  @override
  State<WorkerSetupScreen> createState() => _WorkerSetupScreenState();
}

class _WorkerSetupScreenState extends State<WorkerSetupScreen> {
  // Listahan ng mga kategorya na katugma ng mga tiles sa Dashboard mo pre
  final List<String> _categories = [
    'Plumbing',
    'Electrical',
    'Carpentry',
    'Cleaning',
    'Aircon Repair'
  ];

  String? _selectedCategory;
  bool _isLoading = false;

  // Function para mag-pasa ng data sa Laravel API natin
  Future<void> _saveProfile() async {
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pumili ka muna ng kategorya ng iyong skill pre!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Tinatawagan ang static function sa ApiService na may dalang token at kategorya
      final response = await ApiService.updateWorkerProfile(
        category: _selectedCategory!,
        token: widget.userToken,
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['status'] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully! Pasok na sa database pre. 🔥'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Pagkatapos ma-save, ibabalik natin siya sa Dashboard o Home
        Navigator.pop(context);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sumablay pre: ${responseData['message'] ?? 'Unknown Error'}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: Hindi makakonekta sa server.\n$e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Worker Profile Setup'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Set Up Your Skills',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pumili ng pangunahing kategorya ng iyong serbisyo para mahanap ka ng mga kliyente sa Pasig City.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            
            // 🎯 ANG DROPDOWN FIELD
            const Text(
              'Select Skill Category',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                // 💥 NAITAMA NA PRE: Pinalitan ang Border.clip ng Border.all
                border: Border.all(color: Colors.deepPurple.shade200, width: 2),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCategory,
                  hint: const Text('Pili ka ng Skill mo rito...'),
                  isExpanded: true,
                  icon: const Icon(Icons.arrow_drop_down_circle, color: Colors.deepPurple),
                  items: _categories.map((String category) {
                    return DropdownMenuItem<String>(
                      value: category,
                      child: Text(category, style: const TextStyle(fontSize: 16)),
                    );
                  }).toList(), // Nilinis din natin itong list transformation pre
                  onChanged: (newValue) {
                    setState(() {
                      _selectedCategory = newValue;
                    });
                  },
                ),
              ),
            ),
            
            const Spacer(),
            
            // 🚀 SUBMIT BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Save Profile & Continue',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
