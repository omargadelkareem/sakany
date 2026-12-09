import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const burgundy = Color(0xff800020);
const petrol = Color(0xff124e66);
const soft = Color(0xfff7f1f3);
ThemeData sakanyTheme() {
  final base = ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: burgundy), scaffoldBackgroundColor: Colors.white);
  return base.copyWith(
    textTheme: GoogleFonts.ibmPlexSansArabicTextTheme(base.textTheme),
    navigationBarTheme: NavigationBarThemeData(backgroundColor: burgundy, indicatorColor: Colors.white24, iconTheme: WidgetStateProperty.all(const IconThemeData(color: Colors.white)), labelTextStyle: WidgetStateProperty.all(const TextStyle(color: Colors.white, fontSize: 11))),
    appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: burgundy, elevation: 0),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: burgundy, foregroundColor: Colors.white, minimumSize: const Size(0, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
    inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: soft, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
  );
}
