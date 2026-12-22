import 'package:flutter/material.dart';
import 'couleurs.dart';

/// Hauteur minimale des boutons principaux (EF-ACC-07 : au moins 56 points).
const double hauteurBouton = 64;

ThemeData themeYobbu() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: Couleurs.indigo, primary: Couleurs.indigo, secondary: Couleurs.ocre),
    scaffoldBackgroundColor: Couleurs.creme,
  );
  return base.copyWith(
    // Textes grands et contrastés : lisibles en plein soleil (ENF-11)
    textTheme: base.textTheme.apply(bodyColor: Couleurs.encre, displayColor: Couleurs.encre).copyWith(
          headlineMedium: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Couleurs.encre),
          titleLarge: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Couleurs.encre),
          bodyLarge: const TextStyle(fontSize: 18, color: Couleurs.encre),
        ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(hauteurBouton),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    appBarTheme: const AppBarTheme(backgroundColor: Couleurs.indigo, foregroundColor: Colors.white, centerTitle: true),
  );
}
