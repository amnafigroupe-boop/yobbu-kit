import 'package:flutter/material.dart';
import 'couleurs.dart';

/// Grande tuile avec une icône bien visible et un mot court en dessous.
/// L'icône porte le sens ; le mot aide ceux qui lisent (EF-ACC-02).
class GrosBouton extends StatelessWidget {
  const GrosBouton({
    super.key,
    required this.icone,
    required this.libelle,
    required this.onTap,
    this.couleur = Couleurs.indigo,
    this.hauteur = 160,
  });

  final IconData icone;
  final String libelle;
  final VoidCallback? onTap;
  final Color couleur;
  final double hauteur;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: libelle,
      child: Material(
        color: onTap == null ? couleur.withValues(alpha: 0.45) : couleur,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: LayoutBuilder(builder: (context, contraintes) {
            // Dans un Expanded, la tuile prend toute la hauteur offerte
            final h = hauteur.isFinite ? hauteur : contraintes.maxHeight;
            return SizedBox(
              height: h,
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icone, size: (h * 0.45).clamp(40, 140).toDouble(), color: Colors.white),
                  const SizedBox(height: 8),
                  Text(libelle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}
