import 'package:flutter/material.dart';
import 'couleurs.dart';

/// Deux grandes moitiés : rouge à gauche pour annuler, vert à droite pour valider.
/// Toujours dans cet ordre, sur tous les écrans (EF-ACC-07, EF-ACC-09).
class BarreValiderAnnuler extends StatelessWidget {
  const BarreValiderAnnuler({
    super.key,
    required this.onValider,
    required this.onAnnuler,
    required this.libelleValider,
    required this.libelleAnnuler,
    this.hauteur = 96,
  });

  final VoidCallback? onValider;
  final VoidCallback? onAnnuler;
  final String libelleValider;
  final String libelleAnnuler;
  final double hauteur;

  Widget _moitie(Color couleur, IconData icone, String libelle, VoidCallback? onTap) => Expanded(
        child: Semantics(
          button: true,
          label: libelle,
          child: Material(
            color: onTap == null ? couleur.withValues(alpha: 0.4) : couleur,
            child: InkWell(
              onTap: onTap,
              child: LayoutBuilder(builder: (context, contraintes) {
                // hauteur = double.infinity : la barre prend toute la place offerte (écran d'offre)
                final h = hauteur.isFinite ? hauteur : contraintes.maxHeight;
                return SizedBox(
                  height: h,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icone, size: (h * 0.45).clamp(32, 160).toDouble(), color: Colors.white),
                      Text(libelle,
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _moitie(Couleurs.annuler, Icons.close_rounded, libelleAnnuler, onAnnuler),
      _moitie(Couleurs.valider, Icons.check_rounded, libelleValider, onValider),
    ]);
  }
}
