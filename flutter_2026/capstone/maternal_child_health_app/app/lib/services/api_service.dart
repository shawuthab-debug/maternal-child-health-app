import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  static String baseUrl = 'http://127.0.0.1:8000';

  static Future<dynamic> get(String path) async {
    final response = await http.get(Uri.parse('$baseUrl$path'));
    return _decodeResponse(response, path);
  }

  static Future<dynamic> post(String path, Map<String, dynamic> payload) async {
    final response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    return _decodeResponse(response, path);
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
