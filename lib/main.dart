import 'package:flutter/material.dart';
import 'presentation/shawarma_screen.dart';

void main() => runApp(const ShawarmaApp());

class ShawarmaApp extends StatelessWidget {
  const ShawarmaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Собери шаурму',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFE53946),
        useMaterial3: true,
      ),
      home: const ShawarmaScreen(),
    );
  }
}
