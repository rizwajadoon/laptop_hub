import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'login_screen.dart';
import 'models/laptop_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Laptop Hub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF5F6F8),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF173B63),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF173B63),
          foregroundColor: Colors.white,
        ),
      ),
      home: const LoginScreen(),
    );
  }
}
