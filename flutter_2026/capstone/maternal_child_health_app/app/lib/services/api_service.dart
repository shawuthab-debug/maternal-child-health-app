import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  static String baseUrl = 'http://127.0.0.1:8000';
  static String? _accessToken;

  static Future<dynamic> get(String path) async {
    final response = await http.get(
      Uri.parse('$baseUrl$path'),
      headers: _headers(),
    );
    return _decodeResponse(response, path);
  }

  static Future<dynamic> post(String path, Map<String, dynamic> payload) async {
    final response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: _headers(json: true),
      body: jsonEncode(payload),
    );
    return _decodeResponse(response, path);
  }

  static Future<void> login(String name, String password) async {
    _accessToken = null;
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {'username': name.trim(), 'password': password},
    );
    final result = _decodeResponse(response, '/login') as Map<String, dynamic>;
    _accessToken = result['access_token'] as String?;
    if (_accessToken == null || _accessToken!.isEmpty) {
      throw const FormatException(
          'Login response did not contain an access token.');
    }
  }

  static void clearToken() {
    _accessToken = null;
  }

  static Map<String, String> _headers({bool json = false}) {
    return {
      if (json) 'Content-Type': 'application/json',
      if (_accessToken != null) 'Authorization': 'Bearer $_accessToken',
    };
  }

  static dynamic _decodeResponse(http.Response response, String path) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Request to $baseUrl$path failed (${response.statusCode}): '
        '${response.body}',
      );
    }
    return response.body.isEmpty ? null : jsonDecode(response.body);
  }
}
