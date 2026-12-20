import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'login_screen.dart';
import 'models/laptop_repository.dart';
import 'services/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeController.load();
  try {
    // Never let Firebase startup block the first screen forever: if it is
    // slow or unreachable, show the login screen anyway after the timeout.
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).timeout(const Duration(seconds: 15));
    // Seeding is background work; the UI must not wait for Firestore.
    unawaited(
      LaptopRepository.seedInitialDataIfEmpty().timeout(
        const Duration(seconds: 20),
        onTimeout: () =>
            debugPrint('Seeding initial Firestore data timed out.'),
      ),
    );
  } catch (e) {
    debugPrint('Firebase initialization failed or timed out: $e');
  }
  runApp(const LaptopHubApp());
}

class LaptopHubApp extends StatelessWidget {
  const LaptopHubApp({super.key});

  static const Color navy = Color(0xFF173B63);
  static const Color teal = Color(0xFF14B8A6);

  ThemeData _lightTheme() {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF5F6F8),
      colorScheme: ColorScheme.fromSeed(
        seedColor: navy,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      cardTheme: const CardThemeData(color: Colors.white),
    );
  }

  ThemeData _darkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0D1B2A),
      colorScheme: ColorScheme.fromSeed(
        seedColor: navy,
        brightness: Brightness.dark,
      ).copyWith(primary: teal, surface: const Color(0xFF16283D)),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0D1B2A),
        foregroundColor: Colors.white,
      ),
      cardTheme: const CardThemeData(color: Color(0xFF16283D)),
      dividerTheme: const DividerThemeData(color: Color(0xFF2A415C)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.mode,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: 'Laptop Hub',
          debugShowCheckedModeBanner: false,
          theme: _lightTheme(),
          darkTheme: _darkTheme(),
          themeMode: themeMode,
          home: const LoginScreen(),
        );
      },
    );
  }
}
