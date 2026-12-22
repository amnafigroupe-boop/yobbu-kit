import 'package:flutter/material.dart';
import 'package:yobbu_i18n/yobbu_i18n.dart';
import 'couleurs.dart';

/// Les lieux favoris se reconnaissent à leur icône et à leur couleur, sans lire (EF-ACC-03).
/// Les noms correspondent à l'enum `icone_lieu` de la base.
class IconeLieu {
  IconeLieu._();

  static const _icones = <String, (IconData, Color)>{
    'maison': (Icons.home_rounded, Couleurs.ocre),
    'travail': (Icons.work_rounded, Couleurs.indigo),
    'marche': (Icons.storefront_rounded, Couleurs.soleil),
    'mosquee': (Icons.mosque_rounded, Couleurs.baobab),
    'ecole': (Icons.school_rounded, Color(0xFF6A4C93)),
    'sante': (Icons.local_hospital_rounded, Couleurs.annuler),
    'autre': (Icons.place_rounded, Couleurs.encre),
  };

  static IconData icone(String nom) => (_icones[nom] ?? _icones['autre']!).$1;
  static Color couleur(String nom) => (_icones[nom] ?? _icones['autre']!).$2;
  static String libelle(String nom, Langue langue) => Textes.t('lieu_$nom', langue);
}

/// Pastille ronde d'un lieu favori, avec son icône et son nom.
class PastilleLieu extends StatelessWidget {
  const PastilleLieu({super.key, required this.icone, required this.libelle, required this.onTap});

  final String icone;
  final String libelle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: libelle,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(48),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: IconeLieu.couleur(icone),
              child: Icon(IconeLieu.icone(icone), size: 36, color: Colors.white),
            ),
            const SizedBox(height: 4),
            Text(libelle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}
