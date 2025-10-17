import 'package:flutter/material.dart';
import 'views/splash.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BEACON',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      // darkTheme: AppTheme.lightTheme,
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
    );
  }
}
