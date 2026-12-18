import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/auth_session.dart';

class ApiConfig {
  static const String _envBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  static String get baseUrl {
    if (_envBaseUrl != 'http://127.0.0.1:8000') {
      return _envBaseUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

class ApiService {
  final String baseUrl;
  final http.Client _client;
  static String? _staticToken;

  ApiService({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ?? ApiConfig.baseUrl,
        _client = client ?? http.Client();

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  static void setToken(String? token) => _staticToken = token;
  static void clearToken() => _staticToken = null;

  static Map<String, String> _staticHeaders() => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_staticToken != null) 'Authorization': 'Bearer $_staticToken',
      };

  static dynamic _decodeStaticResponse(http.Response response) {
    final message = response.body.isNotEmpty ? response.body : '';
    if (response.statusCode < 200 || response.statusCode >= 300) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['detail'] != null) {
          throw ApiException(response.statusCode, decoded['detail'].toString());
        }
      } catch (error) {
        if (error is ApiException) rethrow;
      }
      throw ApiException(
        response.statusCode,
        message.isNotEmpty
            ? message
            : 'Request failed (${response.statusCode})',
      );
    }
    if (response.body.isEmpty) return null;
    return jsonDecode(response.body);
  }

  static Future<dynamic> get(String path) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: _staticHeaders(),
    );
    return _decodeStaticResponse(response);
  }

  static Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: _staticHeaders(),
      body: jsonEncode(body),
    );
    return _decodeStaticResponse(response);
  }

  static Future<dynamic> put(String path, Map<String, dynamic> body) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: _staticHeaders(),
      body: jsonEncode(body),
    );
    return _decodeStaticResponse(response);
  }

  static Future<dynamic> delete(String path) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: _staticHeaders(),
    );
    return _decodeStaticResponse(response);
  }

  Map<String, String> _authHeaders(String token) => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  String _extractError(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['detail'] != null) {
        final detail = decoded['detail'];
        if (detail is List) {
          return detail.map((item) {
            if (item is Map) {
              final location = item['loc'];
              final field = location is List && location.isNotEmpty
                  ? location.last.toString()
                  : null;
              final message = item['msg']?.toString();
              if (field != null && message != null) {
                return '$field: $message';
              }
              if (message != null) return message;
            }
            return item.toString();
          }).join('\n');
        }
        return detail.toString();
      }
    } catch (_) {}
    return response.body.isNotEmpty
        ? response.body
        : 'Request failed (${response.statusCode})';
  }

  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    final response = await _client.post(
      _uri('/login'),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Accept': 'application/json',
      },
      body: {
        'username': username.trim(),
        'password': password,
      },
    );

    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, _extractError(response));
    }

    return AuthSession.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> logout(String token) async {
    final response = await _client.post(
      _uri('/logout'),
      headers: _authHeaders(token),
    );
    if (response.statusCode != 200 && response.statusCode != 401) {
      throw ApiException(response.statusCode, _extractError(response));
    }
  }

  Future<Map<String, dynamic>> getMe(String token) async {
    final response = await _client.get(
      _uri('/me'),
      headers: _authHeaders(token),
    );
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, _extractError(response));
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> getAdminUsers(String token) async {
    final response = await _client.get(
      _uri('/admin/users'),
      headers: _authHeaders(token),
    );
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, _extractError(response));
    }
    return jsonDecode(response.body) as List<dynamic>;
  }

  Future<Map<String, dynamic>> createHealthWorker(
    String token, {
    required String name,
    required String email,
    required String phone,
    required String staffId,
    required String facility,
    required String responsibilities,
    required String password,
  }) async {
    final response = await _client.post(
      _uri('/admin/health-workers'),
      headers: _authHeaders(token),
      body: jsonEncode({
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'staff_id': staffId.trim(),
        'facility': facility.trim(),
        'responsibilities': responsibilities.trim(),
        'password': password,
      }),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, _extractError(response));
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<void> setAccountActive(
    String token, {
    required int userId,
    required bool active,
  }) async {
    final response = await _client.put(
      _uri('/admin/users/$userId'),
      headers: _authHeaders(token),
      body: jsonEncode({'is_active': active}),
    );
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, _extractError(response));
    }
  }

  Future<void> deleteHealthWorker(String token, int userId) async {
    final response = await _client.delete(
      _uri('/admin/users/$userId'),
      headers: _authHeaders(token),
    );
    if (response.statusCode != 204) {
      throw ApiException(response.statusCode, _extractError(response));
    }
  }

  Future<Map<String, dynamic>> registerMother(
    String token, {
    required String name,
    String? email,
    required String phone,
    required String password,
    required String dobIso,
    required String village,
    String? dueDateIso,
    String? fatherName,
    String? fatherPhone,
    String? fatherOccupation,
  }) async {
    final response = await _client.post(
      _uri('/health-worker/register-mother'),
      headers: _authHeaders(token),
      body: jsonEncode({
        'name': name.trim(),
        if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
        'phone': phone.trim(),
        'password': password,
        'dob': dobIso.trim(),
        'village': village.trim(),
        if (fatherName != null && fatherName.trim().isNotEmpty)
          'father_name': fatherName.trim(),
        if (fatherPhone != null && fatherPhone.trim().isNotEmpty)
          'father_phone': fatherPhone.trim(),
        if (fatherOccupation != null && fatherOccupation.trim().isNotEmpty)
          'father_occupation': fatherOccupation.trim(),
        if (dueDateIso != null && dueDateIso.trim().isNotEmpty)
          'due_date': dueDateIso.trim(),
      }),
    );
    if (response.statusCode != 201) {
      throw ApiException(response.statusCode, _extractError(response));
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> getMothers(String token) async {
    final response = await _client.get(
      _uri('/mothers'),
      headers: _authHeaders(token),
    );
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, _extractError(response));
    }
    return jsonDecode(response.body) as List<dynamic>;
  }

  Future<Map<String, dynamic>> createChild(
    String token, {
    required int motherId,
    required String name,
    required String dobIso,
    required String sex,
    double? birthWeight,
  }) async {
    final response = await _client.post(
      _uri('/children'),
      headers: _authHeaders(token),
      body: jsonEncode({
        'mother_id': motherId,
        'name': name.trim(),
        'dob': dobIso.trim(),
        'sex': sex.trim(),
        'birth_weight': birthWeight,
      }),
    );
    if (response.statusCode != 201) {
      throw ApiException(response.statusCode, _extractError(response));
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> getChildren(String token) async {
    final response = await _client.get(
      _uri('/children'),
      headers: _authHeaders(token),
    );
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, _extractError(response));
    }
    return jsonDecode(response.body) as List<dynamic>;
  }

  Future<Map<String, dynamic>> recordVisit(
    String token, {
    required int motherId,
    int? childId,
    required String visitDateIso,
    double? weight,
    double? heightCm,
    required String bp,
    required String notes,
  }) async {
    final response = await _client.post(
      _uri('/visits'),
      headers: _authHeaders(token),
      body: jsonEncode({
        'mother_id': motherId,
        'child_id': childId,
        'visit_date': visitDateIso.trim(),
        'weight': weight,
        'height_cm': heightCm,
        'bp': bp.trim(),
        'notes': notes.trim(),
      }),
    );
    if (response.statusCode != 201) {
      throw ApiException(response.statusCode, _extractError(response));
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> getVisits(String token) async {
    final response = await _client.get(
      _uri('/visits'),
      headers: _authHeaders(token),
    );
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, _extractError(response));
    }
    return jsonDecode(response.body) as List<dynamic>;
  }

  Future<Map<String, dynamic>> createReminder(
    String token, {
    required int motherUserId,
    required String message,
    required String sendDateIso,
    bool sent = true,
  }) async {
    final response = await _client.post(
      _uri('/reminders'),
      headers: _authHeaders(token),
      body: jsonEncode({
        'user_id': motherUserId,
        'message': message.trim(),
        'send_date': sendDateIso.trim(),
        'sent': sent,
      }),
    );
    if (response.statusCode != 201) {
      throw ApiException(response.statusCode, _extractError(response));
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> getReminders(String token) async {
    final response = await _client.get(
      _uri('/reminders'),
      headers: _authHeaders(token),
    );
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, _extractError(response));
    }
    return jsonDecode(response.body) as List<dynamic>;
  }

  Future<List<dynamic>> getVaccinations(String token) async {
    final response = await _client.get(
      _uri('/vaccinations'),
      headers: _authHeaders(token),
    );
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, _extractError(response));
    }
    return jsonDecode(response.body) as List<dynamic>;
  }

  Future<Map<String, dynamic>> createVaccination(
    String token, {
    required int childId,
    required String vaccine,
    required String dateDue,
    String? dateGiven,
    required String status,
  }) async {
    final response = await _client.post(
      _uri('/vaccinations'),
      headers: _authHeaders(token),
      body: jsonEncode({
        'child_id': childId,
        'vaccine': vaccine,
        'date_due': dateDue,
        if (dateGiven != null && dateGiven.trim().isNotEmpty)
          'date_given': dateGiven.trim(),
        'status': status,
      }),
    );
    if (response.statusCode != 201) {
      throw ApiException(response.statusCode, _extractError(response));
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
