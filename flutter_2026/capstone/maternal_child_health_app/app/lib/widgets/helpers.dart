import 'package:flutter/material.dart';
import '../screens/login_screen.dart';
import '../services/api_service.dart';
import '../services/store.dart';

void go(BuildContext c, Widget w) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => w));

Future<void> logout(BuildContext c) async {
  final messenger = ScaffoldMessenger.of(c);
  String? logoutError;
  try {
    await ApiService.post('/logout', {});
  } catch (e) {
    logoutError = e.toString();
  }
  ApiService.clearToken();
  Store.current = null;
  if (!c.mounted) return;
  Navigator.pushAndRemoveUntil(
    c,
    MaterialPageRoute(builder: (_) => LoginScreen(apiService: ApiService())),
    (route) => false,
  );
  if (logoutError != null) {
    messenger.showSnackBar(
      SnackBar(content: Text('Could not end the server session: $logoutError')),
    );
  }
}

void snack(BuildContext c, String msg) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(msg)));

Widget gap([double h = 14]) => SizedBox(height: h);
