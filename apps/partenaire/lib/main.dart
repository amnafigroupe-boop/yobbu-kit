import 'package:flutter/material.dart';
import 'package:yobbu_core/yobbu_core.dart';
import 'package:yobbu_i18n/yobbu_i18n.dart';
import 'package:yobbu_ui/yobbu_ui.dart';

import 'ecrans/accueil_partenaire.dart';
import 'ecrans/connexion.dart';
import 'ecrans/inscription.dart';

/// Langue et voix du partenaire. Côté partenaire, la voix est toujours active :
/// on conduit, on ne lit pas son écran.
class SessionPartenaire {
  Langue langue = Langue.wo;
  final voix = VoixService();

  String t(String cle) => Textes.t(cle, langue);
}

final session = SessionPartenaire();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Config.initialiser();
  runApp(const YobbuPartenaire());
}

class YobbuPartenaire extends StatelessWidget {
  const YobbuPartenaire({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yobbu Partenaire',
      debugShowCheckedModeBanner: false,
      theme: themeYobbu(),
      home: const Aiguillage(),
    );
  }
}

class Aiguillage extends StatefulWidget {
  const Aiguillage({super.key});

  @override
  State<Aiguillage> createState() => _AiguillageState();
}

class _AiguillageState extends State<Aiguillage> {
  late Future<Widget> _premier = _choisir();

  Future<Widget> _choisir() async {
    if (!AuthService().estConnecte) return EcranConnexion(onConnecte: _recommencer);
    final p = await PreferencesService().lire();
    session.langue = p.langue;
    session.voix.langue = p.langue;
    final compte = await PartenaireService().monCompte();
    if (compte == null) return EcranInscription(onInscrit: _recommencer);
    return EcranAccueilPartenaire(valide: compte['statut_validation'] == 'valide');
  }

  void _recommencer() => setState(() => _premier = _choisir());

  @override
  Widget build(BuildContext context) => FutureBuilder<Widget>(
        future: _premier,
        builder: (context, s) => s.data ?? const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
}
