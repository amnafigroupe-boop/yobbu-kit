import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yobbu_core/yobbu_core.dart';
import 'package:yobbu_i18n/yobbu_i18n.dart';
import 'package:yobbu_ui/yobbu_ui.dart';

import 'ecrans/accueil.dart';
import 'ecrans/choix_mode.dart';
import 'ecrans/connexion.dart';

/// État partagé de l'application : langue, mode vocal, voix.
class Session extends ChangeNotifier {
  Langue langue = Langue.wo;
  bool guidageVocal = true;
  final voix = VoixService();

  void appliquer(Langue l, bool g) {
    langue = l;
    guidageVocal = g;
    voix.langue = l;
    notifyListeners();
  }

  /// En mode « Je préfère écouter », chaque écran lit sa consigne en arrivant (EF-ACC-12).
  void consigneAuto(Consigne c) {
    if (guidageVocal) voix.consigne(c);
  }

  String t(String cle) => Textes.t(cle, langue);
}

final session = Session();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Config.initialiser();
  runApp(const YobbuClient());
}

class YobbuClient extends StatelessWidget {
  const YobbuClient({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yobbu',
      debugShowCheckedModeBanner: false,
      theme: themeYobbu(),
      home: const Aiguillage(),
    );
  }
}

/// Choisit le premier écran : connexion, choix du mode (premier lancement), ou accueil.
class Aiguillage extends StatefulWidget {
  const Aiguillage({super.key});

  @override
  State<Aiguillage> createState() => _AiguillageState();
}

class _AiguillageState extends State<Aiguillage> {
  late Future<Widget> _premier = _choisir();

  Future<Widget> _choisir() async {
    if (!AuthService().estConnecte) return EcranConnexion(onConnecte: _recommencer);
    final stockage = await SharedPreferences.getInstance();
    if (!(stockage.getBool('mode_choisi') ?? false)) return EcranChoixMode(onChoisi: _recommencer);
    final p = await PreferencesService().lire();
    session.appliquer(p.langue, p.guidageVocal);
    return const EcranAccueil();
  }

  void _recommencer() => setState(() => _premier = _choisir());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _premier,
      builder: (context, s) => s.data ?? const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}
