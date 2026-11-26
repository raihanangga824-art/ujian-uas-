import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'routes/app_routing.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // siapkan nama bulan/hari Bahasa Indonesia untuk DateFormat (intl)
  await initializeDateFormatting('id_ID', null);
  runApp(const DragonBallDeckApp());
}

class DragonBallDeckApp extends StatelessWidget {
  const DragonBallDeckApp({super.key});

  @override
  Widget build(BuildContext context) {
    const bgDark = Color(0xFF0E0C10);
    const surfaceDark = Color(0xFF17141B);
    const softPlum = Color(0xFFE2B4C4);
    const onPlumDark = Color(0xFF141017);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: softPlum,
      brightness: Brightness.dark,
      primary: softPlum,
      onPrimary: onPlumDark,
      secondary: const Color(0xFFC996A8),
      onSecondary: onPlumDark,
      surface: surfaceDark,
      onSurface: Colors.white,
      error: const Color(0xFFFF8FA3),
      onError: onPlumDark,
    );

    return MaterialApp(
      title: 'Dragon Ball Deck',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: bgDark,
        canvasColor: bgDark,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withOpacity(0.06),
          labelStyle: TextStyle(color: Colors.white.withOpacity(0.72)),
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.38)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: softPlum, width: 1.4),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFFF7A90)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFFF7A90), width: 1.4),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: softPlum,
            foregroundColor: onPlumDark,
            disabledBackgroundColor: softPlum.withOpacity(0.35),
            disabledForegroundColor: onPlumDark.withOpacity(0.55),
            elevation: 0,
            minimumSize: const Size.fromHeight(50),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: softPlum,
            foregroundColor: onPlumDark,
            elevation: 0,
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: softPlum,
            side: BorderSide(color: Colors.white.withOpacity(0.16)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: const Color(0xFF261E29),
          contentTextStyle: const TextStyle(color: Colors.white),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      initialRoute: AppRouting.splash,
      onGenerateRoute: AppRouting.onGenerateRoute,
    );
  }
}