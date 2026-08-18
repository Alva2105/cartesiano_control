import 'package:flutter/material.dart';

import 'screens/control_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const CartesianApp());
}

class CartesianApp extends StatelessWidget {
  const CartesianApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cartesiano ESP32',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0D1117),
      ),
      home: const ControlScreen(),
    );
  }
}