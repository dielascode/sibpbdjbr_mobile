import 'package:flutter/material.dart';

import '../features/public/screens/main_screen.dart';
import '../features/public/screens/berita_detail_screen.dart';

class AppRoutes {
  static const String home = '/';
  static const String beritaDetail = '/berita/detail';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(
          builder: (_) => const MainScreen(),
        );

      case beritaDetail:
        final args = settings.arguments;

        return MaterialPageRoute(
          builder: (_) => BeritaDetailScreen(
            article: args is Map<String, dynamic>
                ? args
                : null,
          ),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => const MainScreen(),
        );
    }
  }
}