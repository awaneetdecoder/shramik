import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_constants.dart';
import '../models/models.dart';

// ApiService is a singleton that handles ALL API calls.
// It automatically adds the JWT token to every authenticated request.
// Throws exceptions on errors — caught and shown to users in the UI.
class ApiService {
  // Singleton pattern: only one instance of ApiService in the whole app
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Builds the Authorization header from the stored JWT token
  Future<Map<String, String>> _authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey) ?? '';
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ==================== AUTH ====================

  // Step 1: Request OTP
  Future<Map<String, dynamic>> sendOtp(String phone) async {
    final response = await http.post(
      Uri.parse('${AppConstants.apiBaseUrl}/auth/send-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone': phone}),
    );
    return _handleResponse(response);
  }

  // Step 2: Verify OTP and get JWT
  Future<AuthResponse> verifyOtp(String phone, String otp, String role) async {
    final response = await http.post(
      Uri.parse('${AppConstants.apiBaseUrl}/auth/verify-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone': phone, 'otp': otp, 'role': role}),
    );
    final data = _handleResponse(response);
    return AuthResponse.fromJson(data);
  }

  // ==================== WORKERS ====================

  // Update worker profile (called after first login)
  Future<Worker> updateWorkerProfile(Map<String, dynamic> profileData) async {
    final response = await http.put(
      Uri.parse('${AppConstants.apiBaseUrl}/workers/profile'),
      headers: await _authHeaders(),
      body: jsonEncode(profileData),
    );
    return Worker.fromJson(_handleResponse(response));
  }

  // Worker toggles their availability status
  Future<void> updateAvailability(String status) async {
    final response = await http.patch(
      Uri.parse('${AppConstants.apiBaseUrl}/workers/availability?status=$status'),
      headers: await _authHeaders(),
    );
    _handleResponse(response);
  }

  // Search workers by skill + pincode
  Future<List<Worker>> searchWorkers(String skill, String pincode) async {
    final response = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}/workers/search?skill=$skill&pincode=$pincode'),
      headers: await _authHeaders(),
    );
    final List<dynamic> data = _handleResponse(response);
    return data.map((json) => Worker.fromJson(json)).toList();
  }

  // Get a specific worker's profile
  Future<Worker> getWorkerProfile(int workerId) async {
    final response = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}/workers/$workerId'),
      headers: await _authHeaders(),
    );
    return Worker.fromJson(_handleResponse(response));
  }

  // ==================== JOBS ====================

  // Employer creates a job booking
  Future<Job> createJob(Map<String, dynamic> jobData) async {
    final response = await http.post(
      Uri.parse('${AppConstants.apiBaseUrl}/jobs'),
      headers: await _authHeaders(),
      body: jsonEncode(jobData),
    );
    return Job.fromJson(_handleResponse(response));
  }

  // Update job status (accept, complete, cancel)
  Future<Job> updateJobStatus(int jobId, String status) async {
    final response = await http.patch(
      Uri.parse('${AppConstants.apiBaseUrl}/jobs/$jobId/status?status=$status'),
      headers: await _authHeaders(),
    );
    return Job.fromJson(_handleResponse(response));
  }

  // Rate worker after job completion
  Future<Job> rateJob(int jobId, int rating, String feedback) async {
    final response = await http.post(
      Uri.parse('${AppConstants.apiBaseUrl}/jobs/$jobId/rate'),
      headers: await _authHeaders(),
      body: jsonEncode({'rating': rating, 'feedback': feedback}),
    );
    return Job.fromJson(_handleResponse(response));
  }

  // Worker's job history
  Future<List<Job>> getWorkerJobs() async {
    final response = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}/jobs/worker'),
      headers: await _authHeaders(),
    );
    final List<dynamic> data = _handleResponse(response);
    return data.map((json) => Job.fromJson(json)).toList();
  }

  // Employer's job history
  Future<List<Job>> getEmployerJobs() async {
    final response = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}/jobs/employer'),
      headers: await _authHeaders(),
    );
    final List<dynamic> data = _handleResponse(response);
    return data.map((json) => Job.fromJson(json)).toList();
  }

  // Pending jobs near a worker (by pincode)
  Future<List<Job>> getNearbyJobs(String pincode) async {
    final response = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}/jobs/nearby?pincode=$pincode'),
      headers: await _authHeaders(),
    );
    final List<dynamic> data = _handleResponse(response);
    return data.map((json) => Job.fromJson(json)).toList();
  }

  // ==================== HELPERS ====================

  // Parses response and throws on errors
  dynamic _handleResponse(http.Response response) {
    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    } else {
      // Extract error message from backend's GlobalExceptionHandler response
      throw Exception(body['error'] ?? 'Request failed (${response.statusCode})');
    }
  }
}
