import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'couleurs.dart';

/// Bouton vert « Appeler » : ouvre le téléphone avec le numéro déjà composé (EF-ACC-05).
class BoutonAppeler extends StatelessWidget {
  const BoutonAppeler({super.key, required this.telephone, required this.libelle, this.icone = Icons.call});

  final String telephone;
  final String libelle;
  final IconData icone;

  Future<void> _appeler() async {
    final uri = Uri(scheme: 'tel', path: telephone);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: _appeler,
      icon: Icon(icone, size: 32),
      label: Text(libelle),
      style: ElevatedButton.styleFrom(backgroundColor: Couleurs.valider, foregroundColor: Colors.white),
    );
  }
}
