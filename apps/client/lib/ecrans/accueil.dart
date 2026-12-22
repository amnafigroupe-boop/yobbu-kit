import 'package:flutter/material.dart';
import 'package:yobbu_core/yobbu_core.dart';
import 'package:yobbu_i18n/yobbu_i18n.dart';
import 'package:yobbu_ui/yobbu_ui.dart';
import '../main.dart';
import 'commande_course.dart';

/// Accueil : deux grandes images, la moto et l'assiette. Rien à lire (EF-ACC-02).
class EcranAccueil extends StatefulWidget {
  const EcranAccueil({super.key});

  @override
  State<EcranAccueil> createState() => _EcranAccueilState();
}

class _EcranAccueilState extends State<EcranAccueil> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => session.consigneAuto(Consigne.accueil));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yobbu'), actions: [
        BoutonHautParleur(onTap: () => session.voix.consigne(Consigne.accueil)),
      ]),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Expanded(
            child: GrosBouton(
              icone: Icons.two_wheeler_rounded,
              libelle: session.t('moto'),
              couleur: Couleurs.ocre,
              hauteur: double.infinity,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EcranCommandeCourse())),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GrosBouton(
              icone: Icons.restaurant_rounded,
              libelle: session.t('repas'),
              couleur: Couleurs.baobab,
              hauteur: double.infinity,
              onTap: null, // les repas arrivent au sprint 9
            ),
          ),
          const SizedBox(height: 20),
          BoutonAppeler(telephone: Config.telephoneAide, libelle: session.t('appeler_aide'), icone: Icons.support_agent),
        ]),
      ),
    );
  }
}
