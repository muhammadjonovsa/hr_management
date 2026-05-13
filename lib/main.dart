import 'package:flutter/material.dart';

import 'ui/main_presentation_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HrManagementApp());
}

class HrManagementApp extends StatelessWidget {
  const HrManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HR Management',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Times New Roman',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B57D0)),
      ),
      home: const MainPresentationScreen(),
    );
  }
}
