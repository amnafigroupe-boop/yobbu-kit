import 'package:flutter/material.dart';
import 'package:yobbu_i18n/yobbu_i18n.dart';
import 'couleurs.dart';

/// Un montant en très gros chiffres, avec un bouton pour l'entendre (EF-ACC-08).
class MontantAffiche extends StatelessWidget {
  const MontantAffiche({super.key, required this.fcfa, required this.onEcouter});

  final int fcfa;
  final VoidCallback onEcouter;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: formaterMontant(fcfa),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.payments_outlined, size: 40, color: Couleurs.baobab),
          const SizedBox(width: 12),
          Text(formaterMontant(fcfa),
              style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, color: Couleurs.encre)),
          IconButton(iconSize: 40, onPressed: onEcouter, icon: const Icon(Icons.volume_up, color: Couleurs.ocre)),
        ],
      ),
    );
  }
}
