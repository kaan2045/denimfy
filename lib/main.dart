import 'package:flutter/material.dart';
import 'ana_sayfa.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Denimfy',
      theme: ThemeData(
        primaryColor: const Color(0xFF041A3B),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF041A3B),
          primary: const Color(0xFF041A3B),
        ),
        useMaterial3: true,
      ),
      home: const AnaSayfa(), // Direkt ana sayfa, login zorunlu değil
    );
  }
}
