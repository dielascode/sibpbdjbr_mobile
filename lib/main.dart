import 'package:flutter/material.dart';

import 'app/routes.dart';

void main() {
  runApp(const SIBPBDApp());
}

class SIBPBDApp extends StatelessWidget {
  const SIBPBDApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'SI-BPBD Jember',

      initialRoute: AppRoutes.home,

      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}