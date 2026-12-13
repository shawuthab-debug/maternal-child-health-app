import 'package:flutter/foundation.dart';

class ApiConfig {
  /// Matches your FastAPI backend localhost (`http://127.0.0.1:8000`).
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
