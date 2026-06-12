import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:skillhub_app/services/api_service.dart'; // In-import natin ang API service mo

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  
  String _selectedRole = 'client'; 
  bool _isLoading = false; // Indicator kung nagpapasa pa ng data sa server

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // Eto na ang totoong function na tatawag sa Laravel Backend mo pre!
  void _submitRegister() async {
    // 1. Validasyon kung may bakanteng fields
    if (_nameController.text.isEmpty || 
        _emailController.text.isEmpty || 
        _passwordController.text.isEmpty || 
        _phoneController.text.isEmpty) {
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mangyaring pakisagutan ang lahat ng fields.')),
      );
      return;
    }

    setState(() {
      _isLoading = true; // Simulan ang loading animation
    });

    try {
      // 2. Tawagin ang registerUser mula sa ApiService natin
      final response = await ApiService.registerUser(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        phone: _phoneController.text,
        role: _selectedRole,
      );

      // 3. Basahin ang status code na ibinalik ni Laravel
      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        // Magpakita ng success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration Successful: ${responseData['message'] ?? 'Welcome to SkillHub!'}')),
        );

        // TODO: Pwede nating i-redirect si user sa Login Screen dito mamaya
        _nameController.clear();
        _emailController.clear();
        _passwordController.clear();
        _phoneController.clear();
      } else {
        // Kung may error sa Laravel side (halimbawa: Email taken na)
        final errorData = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration Failed: ${errorData['message'] ?? 'Tingnan ang iyong inputs.'}')),
        );
      }
    } catch (e) {
      // Kung hindi maka-konekta sa IP ng computer (offline o nakasara ang artisan serve)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: Hindi makakonekta sa server. Naka-serve ba ang Laravel?')),
      );
    } finally {
      setState(() {
        _isLoading = false; // Patayin ang loading animation
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(' SkillHub'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Create an Account',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            const SizedBox(height: 20),

            const Text('Register as:', style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButton<String>(
              value: _selectedRole,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: 'client', child: Text('Client (Maghahanap ng Serbisyo)')),
                DropdownMenuItem(value: 'worker', child: Text('Worker (Mag-aalok ng Serbisyo)')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedRole = value!;
                });
              },
            ),
            const SizedBox(height: 30),

            // Register Button na nagbabago kapag naka-loading state
            _isLoading
                ? const Center(child: CircularProgressIndicator()) // Spinner kapag nagpapadala ng data
                : ElevatedButton(
                    onPressed: _submitRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text('Register', style: TextStyle(fontSize: 16)),
                  ),
          ],
        ),
      ),
    );
  }
}