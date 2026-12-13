import 'package:flutter/material.dart';
import 'screens/welcome_screen.dart';
import 'services/seed_data.dart';
import 'widgets/app_background.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await seedDemoData();
  runApp(const MaternalHealthApp());
}

class MaternalHealthApp extends StatelessWidget {
  const MaternalHealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Maternal and Child Health',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF397354),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.transparent,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF397354),
          foregroundColor: Colors.white,
        ),
      ),
      builder: (context, child) {
        return AppBackground(child: child ?? const SizedBox.shrink());
      },
      home: const WelcomeScreen(),
    );
  }
}
