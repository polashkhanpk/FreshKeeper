import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'data/food_store.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  final store = FoodStore();
  await store.load();
  runApp(FreshKeeperApp(store: store));
}

class AppColors {
  static const canvas = Color(0xfff6f8f2), paper = Color(0xffffffff);
  static const moss = Color(0xff1f5c45), mossDeep = Color(0xff103b2c);
  static const mossTint = Color(0xffe4f2e8), lime = Color(0xffc9e968);
  static const amber = Color(0xffe69b35), rust = Color(0xffc94e3d);
  static const ink = Color(0xff16291f),
      soft = Color(0xff718178),
      line = Color(0xffe3e9df);
}

ThemeData appTheme() => ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.canvas,
      colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.moss, surface: Colors.white),
      textTheme: GoogleFonts.interTextTheme().apply(bodyColor: AppColors.ink),
      appBarTheme: AppBarTheme(
          backgroundColor: AppColors.canvas,
          foregroundColor: AppColors.ink,
          elevation: 0,
          titleTextStyle: GoogleFonts.spaceGrotesk(
              fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.ink)),
      cardTheme: CardThemeData(
          color: AppColors.paper,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22))),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 17, vertical: 18),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
            borderSide: const BorderSide(color: AppColors.line)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
            borderSide: const BorderSide(color: AppColors.line)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
            borderSide: const BorderSide(color: AppColors.moss, width: 1.7)),
        labelStyle: const TextStyle(color: AppColors.soft),
      ),
      filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
              backgroundColor: AppColors.moss,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 17),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17)),
              textStyle: GoogleFonts.inter(fontWeight: FontWeight.w700))),
    );
