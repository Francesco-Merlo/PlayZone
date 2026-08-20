// lib/app_theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  // 1.in questa sezione di codice andiamo a definire e stabilire i colori base da utilizzare.
  static const Color primaryColor = Colors.deepPurpleAccent;
  static const Color secondaryColor = Colors.black87;

  // 2. in questa porzione di codice invece creiamo il Tema Globale
  static ThemeData get gamingTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness
          .dark, // questo serve per impostare i testi bianchi di default
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        surface: secondaryColor,
      ),
      scaffoldBackgroundColor: secondaryColor,

      //QUI PRECIASIAMO LO STILE GLOBALE PER TUTTI I CAMPI DI TESTO (TextField)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white10,
        labelStyle: const TextStyle(color: Colors.grey),
        prefixIconColor: primaryColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.all(16),
      ),

      // QUI INVECE CREIAMO LO STILE GLOBALE PER TUTTI I BOTTONI (ElevatedButton)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          textStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
