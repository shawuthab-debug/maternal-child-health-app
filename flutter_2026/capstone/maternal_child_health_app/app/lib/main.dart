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
    const pink = Color(0xFFC2185B);
    const blue = Color(0xFF1976D2);
    const blush = Color(0xFFFFF7FA);
    const blushBorder = Color(0xFFF1C6D4);
    const paleBlue = Color.fromARGB(255, 131, 161, 218);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Maternal and Child Health',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.transparent,
        colorScheme: ColorScheme.fromSeed(
          seedColor: pink,
          primary: pink,
          secondary: blue,
          tertiary: const Color(0xFF64B5F6),
          surface: blush,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: pink,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: blush,
          elevation: 1,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: blushBorder),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: pink,
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFFE7B7C9),
            disabledForegroundColor: const Color(0xFF704052),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: pink,
            side: const BorderSide(color: pink),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: blue),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: blush,
          indicatorColor: const Color(0xFFF9DCE6),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              color: states.contains(WidgetState.selected) ? pink : blue,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Color.lerp(blush, paleBlue, 0.18),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: pink, width: 2),
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
      ),
      builder: (context, child) {
        return AppBackground(child: child ?? const SizedBox.shrink());
      },
      home: const WelcomeScreen(),
    );
  }
}
