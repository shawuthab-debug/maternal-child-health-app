import 'package:flutter/material.dart';
import 'login_screen.dart';
import '../widgets/helpers.dart';
import '../widgets/mch_logo.dart';
import '../services/api_service.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: SizedBox(
                    height: 230,
                    width: double.infinity,
                    child: Image.asset(
                      'assets/images/maternity-care.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                gap(12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F6),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'Caring for mothers and little ones',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF704052),
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                gap(20),
                const MchLogo(),
                gap(18),
                const Text(
                  'Welcome to Maternal and Child Health Monitoring System',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                gap(10),
                Text(
                  'A friendly place to support healthy pregnancies, growing families, and every new beginning.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                gap(28),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LoginScreen(apiService: ApiService()),
                      ),
                    ),
                    child: const Text('Get Started'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
