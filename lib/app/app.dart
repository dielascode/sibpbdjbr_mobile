import 'package:flutter/material.dart';
import 'theme.dart';
import '../features/public/screens/home_screen.dart';

class SIBPBDApp extends StatelessWidget {
  const SIBPBDApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIBPBD',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,

      home: const HomeScreen(),
    );
  }
}