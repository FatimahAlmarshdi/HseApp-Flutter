import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:5141/api';
    if (Platform.isAndroid) return 'http://10.0.2.2:5141/api';
    return 'http://localhost:5141/api';
  }

  // --- AUTH ---
  static Future<Map<String, dynamic>?> login(
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> register(
    String fullName,
    String email,
    String password, {
    String role = 'Employee',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'fullName': fullName,
          'email': email,
          'password': password,
          'role': role,
        }),
      );

      if (response.statusCode == 200) {
        return {'success': true};
      } else {
        return {'success': false, 'message': response.body};
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection to server failed'};
    }
  }

  static Future<List<dynamic>> getUsers() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/auth/users'));
      if (response.statusCode == 200) return jsonDecode(response.body);
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<bool> updateRole(String email, String role) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/auth/update-role'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'role': role}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // --- USER PROFILE & NOTIFICATIONS ---
  static Future<Map<String, dynamic>?> getProfile() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/auth/profile'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<bool> updateProfile(Map<String, dynamic> profileData) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/auth/profile'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(profileData),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<List<dynamic>> getNotifications() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/notifications'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // --- EMPLOYEE ---
  static Future<bool> createReport(Map<String, dynamic> reportData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/reports'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(reportData),
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<List<dynamic>> getMyReports() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/reports/my-reports'));
      if (response.statusCode == 200) return jsonDecode(response.body);
      return [];
    } catch (e) {
      return [];
    }
  }

  // --- INSPECTOR ---
  static Future<List<dynamic>> getInspectorIncoming() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/reports/inspector/incoming'),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<bool> inspectorAction(
    int id,
    String decision,
    String comment,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/reports/$id/inspector-action'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'decision': decision, 'comment': comment}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // --- SUPERVISOR ---
  static Future<List<dynamic>> getSupervisorIncoming() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/reports/supervisor/incoming'),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<bool> supervisorAction(
    int id,
    String decision,
    String note,
    String? assignedTo,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/reports/$id/supervisor-action'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'decision': decision,
          'note': note,
          'assignedTo': assignedTo ?? '',
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // New: Get Solved (for closing)
  static Future<List<dynamic>> getSupervisorSolved() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/reports/supervisor/solved'),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
      return [];
    } catch (e) {
      return [];
    }
  }

  // New: Evaluate Solution (Approve or Return)
  static Future<bool> evaluateSolution(
    int id,
    String decision,
    String note,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/reports/$id/evaluate-solution'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'decision': decision, 'note': note}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // --- EMPLOYEE INBOX (ASSIGNED TASKS) ---
  static Future<List<dynamic>> getMyAssignedReports(String email) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/reports/my-tasks?email=$email'),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
      return [];
    } catch (e) {
      return [];
    }
  }

  // UPDATED: Submit CAPA Response
  static Future<bool> submitCapaResponse(
    int id,
    String correctiveAction,
    String preventiveAction, {
    String? photoUrl,
    String? reply,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/reports/$id/recipient-reply'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'correctiveAction': correctiveAction,
          'preventiveAction': preventiveAction,
          'photoUrl': photoUrl,
          'reply': reply ?? 'CAPA Response Submitted',
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // --- SURVEY ---
  static Future<List<dynamic>> getInspectionQuestions() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/inspection/questions'),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<bool> submitInspection(
    Map<String, dynamic> reportData,
    List<Map<String, dynamic>> responses,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/inspection/submit'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'report': reportData, 'responses': responses}),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }
}
