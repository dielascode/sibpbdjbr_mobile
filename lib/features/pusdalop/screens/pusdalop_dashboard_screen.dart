import 'package:flutter/material.dart';

class PusdalopDashboardScreen extends StatelessWidget {
  const PusdalopDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FB),

      appBar: AppBar(
        title: const Text('Pusdalops PB Jember'),
        backgroundColor: const Color(0xFF12385F),
        foregroundColor: Colors.white,
      ),

      body: const Center(
        child: Text(
          'Dashboard Pusdalops',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}