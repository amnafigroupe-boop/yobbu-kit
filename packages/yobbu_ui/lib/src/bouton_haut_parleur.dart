import 'package:flutter/material.dart';
import 'couleurs.dart';

/// Le bouton haut-parleur présent sur chaque écran : il relit la consigne (EF-ACC-01).
/// Placé toujours au même endroit (en haut à droite) pour qu'on le retrouve sans chercher.
class BoutonHautParleur extends StatelessWidget {
  const BoutonHautParleur({super.key, required this.onTap, this.enLecture = false});

  final VoidCallback onTap;
  final bool enLecture;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Écouter',
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Material(
          color: enLecture ? Couleurs.ocre : Couleurs.soleil,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 56,
              height: 56,
              child: Icon(enLecture ? Icons.graphic_eq : Icons.volume_up, size: 32, color: Couleurs.encre),
            ),
          ),
        ),
      ),
    );
  }
}
