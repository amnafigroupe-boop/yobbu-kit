import 'package:flutter/material.dart';

/// Palette Yobbu. Les couleurs ont TOUJOURS le même sens (EF-ACC-07) :
/// vert = valider / appeler, rouge = annuler / refuser.
class Couleurs {
  Couleurs._();

  static const indigo = Color(0xFF1E2756);
  static const ocre = Color(0xFFC2562B);
  static const soleil = Color(0xFFE8A92B);
  static const baobab = Color(0xFF2F6B45);
  static const creme = Color(0xFFFBF4E6);
  static const sable = Color(0xFFF3E6CF);
  static const encre = Color(0xFF2A211C);

  /// Valider, accepter, appeler.
  static const valider = Color(0xFF1E8E3E);

  /// Annuler, refuser.
  static const annuler = Color(0xFFC62828);
}
