/// services/api_service.dart
/// ───────────────────────────
/// All HTTP calls to the backend for the Electrician app.
///
/// BASE URL — same backend as the user app, different endpoints:
///   Android emulator → http://10.0.2.2:3000/api/electrician
///   iOS simulator    → http://127.0.0.1:3000/api/electrician
///   Real device      → http://YOUR_PC_IP:3000/api/electrician

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ElectricianApiService {
  // ── Change this to match your setup ──────────
  static const String _base = 'http://10.0.2.2:3000/api/electrician';

  // ── Helpers ───────────────────────────────────
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('e_token');
  }

  static Future<Map<String, String>> _headers() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Map<String, dynamic> _handleError(dynamic e) {
    if (e is SocketException) {
      return {'success': false, 'message': 'No internet. Is the server running?'};
    }
    return {'success': false, 'message': 'Something went wrong. Try again.'};
  }

  // ── AUTH ──────────────────────────────────────

  /// Login with phone + password.
  /// Default password for seeded electricians: "electrician123"
  static Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$_base/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': phone, 'password': password}),
      ).timeout(const Duration(seconds: 15));
      return jsonDecode(res.body);
    } catch (e) { return _handleError(e); }
  }

  /// Set a new password (call once for seeded accounts).
  static Future<Map<String, dynamic>> setPassword({
    required String phone,
    required String newPassword,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$_base/set-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': phone, 'newPassword': newPassword}),
      ).timeout(const Duration(seconds: 15));
      return jsonDecode(res.body);
    } catch (e) { return _handleError(e); }
  }

  // ── JOBS ──────────────────────────────────────

  /// Get all jobs for this electrician (pending, active, history).
  static Future<Map<String, dynamic>> getMyJobs(int electricianId) async {
    try {
      final headers = await _headers();
      final res = await http.get(
        Uri.parse('$_base/jobs/$electricianId'),
        headers: headers,
      ).timeout(const Duration(seconds: 15));
      return jsonDecode(res.body);
    } catch (e) { return _handleError(e); }
  }

  /// Accept a job — first to call wins.
  static Future<Map<String, dynamic>> acceptJob({
    required int complaintId,
    required int electricianId,
  }) async {
    try {
      final headers = await _headers();
      final res = await http.post(
        Uri.parse('$_base/accept-job'),
        headers: headers,
        body: jsonEncode({'complaintId': complaintId, 'electricianId': electricianId}),
      ).timeout(const Duration(seconds: 15));
      return jsonDecode(res.body);
    } catch (e) { return _handleError(e); }
  }

  /// Mark a job as completed.
  static Future<Map<String, dynamic>> completeJob({
    required int complaintId,
    required int electricianId,
  }) async {
    try {
      final headers = await _headers();
      final res = await http.post(
        Uri.parse('$_base/complete-job'),
        headers: headers,
        body: jsonEncode({'complaintId': complaintId, 'electricianId': electricianId}),
      ).timeout(const Duration(seconds: 15));
      return jsonDecode(res.body);
    } catch (e) { return _handleError(e); }
  }

  /// Toggle online/offline availability.
  static Future<Map<String, dynamic>> toggleAvailability({
    required int  electricianId,
    required bool availability,
  }) async {
    try {
      final headers = await _headers();
      final res = await http.post(
        Uri.parse('$_base/toggle-availability'),
        headers: headers,
        body: jsonEncode({'electricianId': electricianId, 'availability': availability}),
      ).timeout(const Duration(seconds: 15));
      return jsonDecode(res.body);
    } catch (e) { return _handleError(e); }
  }

  /// Get profile + stats.
  static Future<Map<String, dynamic>> getProfile(int id) async {
    try {
      final headers = await _headers();
      final res = await http.get(
        Uri.parse('$_base/profile/$id'),
        headers: headers,
      ).timeout(const Duration(seconds: 15));
      return jsonDecode(res.body);
    } catch (e) { return _handleError(e); }
  }
}
