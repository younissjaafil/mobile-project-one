import 'dart:convert';
import 'package:http/http.dart' as http;

class HttpMongoDBService {
  // Toggle between local and production
  static const String localUrl = 'http://localhost:3000/api';
  static const String productionUrl =
      'https://medpillbackend-production.up.railway.app/api';

  // Change this to switch environments
  static const String baseUrl = productionUrl; // or localUrl

  // Check if user exists
  Future<bool> userExists(String username) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/users/$username'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['exists'] == true;
      }
      return false;
    } catch (e) {
      print('Error checking user: $e');
      return false;
    }
  }

  // Create new user
  Future<bool> createUser(String username) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error creating user: $e');
      return false;
    }
  }

  // Update last login
  Future<void> updateLastLogin(String username) async {
    try {
      await http.put(
        Uri.parse('$baseUrl/users/$username/login'),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      print('Error updating last login: $e');
    }
  }

  // Save medicine for user
  Future<bool> saveMedicine(
    String username,
    Map<String, dynamic> medicineData,
  ) async {
    try {
      medicineData['username'] = username;
      medicineData['createdAt'] =
          medicineData['createdAt'] ?? DateTime.now().toIso8601String();

      final response = await http.post(
        Uri.parse('$baseUrl/medicines'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(medicineData),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error saving medicine: $e');
      return false;
    }
  }

  // Get all medicines for user
  Future<List<Map<String, dynamic>>> getMedicines(String username) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/medicines/$username'),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> medicines = data['medicines'];
        return medicines.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting medicines: $e');
      return [];
    }
  }

  // Update medicine
  Future<bool> updateMedicine(
    String medicineId,
    Map<String, dynamic> updates,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/medicines/$medicineId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(updates),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating medicine: $e');
      return false;
    }
  }

  // Delete medicine
  Future<bool> deleteMedicine(String medicineId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/medicines/$medicineId'),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting medicine: $e');
      return false;
    }
  }

  // Check if server is available
  Future<bool> isServerAvailable() async {
    try {
      final root = baseUrl.replaceFirst(RegExp(r'/api/?$'), '');
      final response = await http
          .get(Uri.parse('$root/health'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
