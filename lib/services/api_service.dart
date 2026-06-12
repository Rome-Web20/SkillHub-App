import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Ginamit natin ang 10.0.2.2 para ma-access ng emulator ang localhost ng PC mo
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // 1. FUNCTION PARA SA REGISTRATION
  static Future<http.Response> registerUser({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {
    final url = Uri.parse('$baseUrl/register');

    try {
      return await http.post(
        url,
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'phone_number': phone,
          'role': role,
        }),
      );
    } catch (e) {
      throw Exception('Failed to connect to server: $e');
    }
  }

  // 2. FUNCTION PARA SA LOGIN
  static Future<http.Response> loginUser({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/login');

    try {
      return await http.post(
        url,
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
    } catch (e) {
      throw Exception('Failed to connect to server: $e');
    }
  }

  // 3. FUNCTION PARA SA PAG-FETCH NG WORKERS
  static Future<http.Response> getWorkersByCategory(String category) async {
    final url = Uri.parse('$baseUrl/workers/$category');
    
    try {
      return await http.get(
        url,
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      );
    } catch (e) {
      throw Exception('Failed to connect to server: $e');
    }
  }

  // 4. FUNCTION PARA SA PAG-UPDATE NG WORKER PROFILE
  static Future<http.Response> updateWorkerProfile({
    required String category,
    required String token,
  }) async {
    final url = Uri.parse('$baseUrl/worker/update-profile');

    try {
      return await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'skills_category': category}),
      );
    } catch (e) {
      throw Exception('Failed to connect to server: $e');
    }
  }

  // 5. FUNCTION PARA SA PAG-CREATE NG BOOKING
  static Future<http.Response> createBooking({
    required int workerId,
    required String category,
    required String token,
  }) async {
    final url = Uri.parse('$baseUrl/bookings');
    
    try {
      return await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'worker_id': workerId,
          'category': category,
        }),
      );
    } catch (e) {
      throw Exception('Failed to connect to server: $e');
    }
  }

  // 6. FUNCTION PARA SA PAGKUHA NG BOOKINGS (MY BOOKINGS)
  static Future<http.Response> getMyBookings(String token) async {
    final url = Uri.parse('$baseUrl/my-bookings');
    
    try {
      return await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
    } catch (e) {
      throw Exception('Failed to connect to server: $e');
    }
  }

  // 7. 🚀 BAGONG DAGDAG: UPDATE BOOKING STATUS (Para sa Real-Time Tracking Flow)
  static Future<http.Response> updateBookingStatus({
    required int bookingId,
    required String newStatus,
    required String token,
  }) async {
    final url = Uri.parse('$baseUrl/bookings/$bookingId/status');
    
    try {
      return await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'status': newStatus,
        }),
      );
    } catch (e) {
      throw Exception('Failed to connect to server: $e');
    }
  }
}