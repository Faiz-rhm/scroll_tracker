import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'presentation/pages/home_page.dart';

void main() {
  runApp(const ScrollVisibilityApp());
}

/// Root application widget.
/// 
/// This app demonstrates scroll visibility detection and programmatic
/// scrolling using Flutter's built-in widgets and APIs.
class ScrollVisibilityApp extends StatelessWidget {
  const ScrollVisibilityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Scroll Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomePage(),
    );
  }
}
