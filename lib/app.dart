import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'theme/app_colors.dart';

class PatunganApp extends StatelessWidget {
  const PatunganApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Patungan Tagihan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.surface,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.green,
          surface: AppColors.surface,
          primary: AppColors.green,
          onPrimary: AppColors.white,
          onSurface: AppColors.ink,
          error: AppColors.red,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: AppColors.ink, fontSize: 16),
          bodyMedium: TextStyle(color: AppColors.muted, fontSize: 14),
          bodySmall: TextStyle(color: AppColors.muted, fontSize: 12),
          titleLarge: TextStyle(
            color: AppColors.ink,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
          titleMedium: TextStyle(
            color: AppColors.ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
          titleSmall: TextStyle(
            color: AppColors.ink,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
