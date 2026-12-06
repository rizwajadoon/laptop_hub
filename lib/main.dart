import 'package:flutter/material.dart';

import 'login_screen.dart';

// Main Function
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const LaptopHubApp());
}

// Main Application
class LaptopHubApp extends StatelessWidget {
  const LaptopHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Laptop Hub',
      debugShowCheckedModeBanner: false,

      // App Theme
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

      // Active Screen
      home: const LoginScreen(),
    );
  }
}
