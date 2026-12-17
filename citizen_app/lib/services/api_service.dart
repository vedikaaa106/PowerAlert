/// services/api_service.dart
/// ──────────────────────────
/// Central service for all HTTP calls to the Node.js backend.
///
/// BASE URL:
///   • Android emulator  → 10.0.2.2:3000  (maps to your PC's localhost)
///   • iOS simulator     → 127.0.0.1:3000
///   • Real device       → use your PC's local IP, e.g. 192.168.1.100:3000
///
/// All API calls return a Map so callers can check result['success'].

import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // ── Change this when running on a real device ──
  // Android emulator: 10.0.2.2
  // iOS simulator:    127.0.0.1
  // Real phone:       your computer's local IP (e.g. 192.168.1.5)
  static const String _baseUrl = "http://10.0.2.2:3000/api";

  // ── Helpers ──────────────────────────────────────────────────────

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> _authHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ── AUTH ─────────────────────────────────────────────────────────

  /// Register a new user account.
  /// Returns: { success, message, userId? }
  static Future<Map<String, dynamic>> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/auth/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'name': name, 'phone': phone, 'password': password}),
          )
          .timeout(const Duration(seconds: 15));

      return jsonDecode(response.body) as Map<String, dynamic>;
    } on SocketException {
      return {'success': false, 'message': 'No internet connection.'};
    } catch (e) {
      return {'success': false, 'message': 'Connection failed. Is the server running?'};
    }
  }

  /// Log in and receive a JWT token.
  /// Returns: { success, message, token?, user? }
  static Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/auth/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'phone': phone, 'password': password}),
          )
          .timeout(const Duration(seconds: 15));

      return jsonDecode(response.body) as Map<String, dynamic>;
    } on SocketException {
      return {'success': false, 'message': 'No internet connection.'};
    } catch (e) {
      return {'success': false, 'message': 'Connection failed. Is the server running?'};
    }
  }

  // ── COMPLAINTS ───────────────────────────────────────────────────

  /// Submit a new complaint with an optional photo.
  /// Returns: { success, message, complaintId? }
  static Future<Map<String, dynamic>> reportComplaint({
    required String type,
    required String location,
    File? photo,
  }) async {
    try {
      final token = await _getToken();

      // Use MultipartRequest because we might attach a photo file
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/report-complaint'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.fields['type']           = type;
      request.fields['location']       = location;

      if (photo != null) {
        request.files.add(
          await http.MultipartFile.fromPath('photo', photo.path),
        );
      }

      final streamed  = await request.send().timeout(const Duration(seconds: 30));
      final response  = await http.Response.fromStream(streamed);

      return jsonDecode(response.body) as Map<String, dynamic>;
    } on SocketException {
      return {'success': false, 'message': 'No internet connection.'};
    } catch (e) {
      return {'success': false, 'message': 'Failed to submit complaint. Try again.'};
    }
  }

  /// Get all complaints for a given user.
  /// Returns: { success, complaints: [...] }
  static Future<Map<String, dynamic>> getUserComplaints(int userId) async {
    try {
      final headers  = await _authHeaders();
      final response = await http
          .get(Uri.parse('$_baseUrl/complaints/$userId'), headers: headers)
          .timeout(const Duration(seconds: 15));

      return jsonDecode(response.body) as Map<String, dynamic>;
    } on SocketException {
      return {'success': false, 'message': 'No internet connection.'};
    } catch (e) {
      return {'success': false, 'message': 'Failed to fetch complaints.'};
    }
  }

  // ── ELECTRICIANS ─────────────────────────────────────────────────

  /// Get all available electricians.
  /// Returns: { success, electricians: [...] }
  static Future<Map<String, dynamic>> getAvailableElectricians() async {
    try {
      final headers  = await _authHeaders();
      final response = await http
          .get(Uri.parse('$_baseUrl/available-electricians'), headers: headers)
          .timeout(const Duration(seconds: 15));

      return jsonDecode(response.body) as Map<String, dynamic>;
    } on SocketException {
      return {'success': false, 'message': 'No internet connection.'};
    } catch (e) {
      return {'success': false, 'message': 'Failed to fetch electricians.'};
    }
  }

  /// Electrician accepts a job.
  /// Returns: { success, message }
  static Future<Map<String, dynamic>> acceptJob({
    required int complaintId,
    required int electricianId,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/accept-job'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'complaintId':   complaintId,
              'electricianId': electricianId,
            }),
          )
          .timeout(const Duration(seconds: 15));

      return jsonDecode(response.body) as Map<String, dynamic>;
    } on SocketException {
      return {'success': false, 'message': 'No internet connection.'};
    } catch (e) {
      return {'success': false, 'message': 'Failed to accept job.'};
    }
  }
}
