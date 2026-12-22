import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yobbu_core/yobbu_core.dart';
import 'package:yobbu_i18n/yobbu_i18n.dart';
import 'package:yobbu_ui/yobbu_ui.dart';
import '../main.dart';

/// Premier lancement : la langue, puis « Je préfère écouter » ou « Je préfère lire » (EF-ACC-12).
/// Chaque choix se fait en touchant une grande image ; la voix explique avant.
class EcranChoixMode extends StatefulWidget {
  const EcranChoixMode({super.key, required this.onChoisi});

  final VoidCallback onChoisi;

  @override
  State<EcranChoixMode> createState() => _EcranChoixModeState();
}

class _EcranChoixModeState extends State<EcranChoixMode> {
  Langue? _langue;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => session.voix.consigne(Consigne.bienvenue));
  }

  void _choisirLangue(Langue l) {
    setState(() => _langue = l);
    session.appliquer(l, true);
    session.voix.consigne(Consigne.bienvenue); // la voix répète dans la langue choisie
  }

  Future<void> _choisirMode(bool ecouter) async {
    final l = _langue ?? Langue.wo;
    await PreferencesService().enregistrer(l, ecouter);
    session.appliquer(l, ecouter);
    final stockage = await SharedPreferences.getInstance();
    await stockage.setBool('mode_choisi', true);
    widget.onChoisi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yobbu'), actions: [
        BoutonHautParleur(onTap: () => session.voix.consigne(Consigne.bienvenue)),
      ]),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: _langue == null
            ? Column(children: [
                Expanded(child: GrosBouton(icone: Icons.record_voice_over, libelle: 'Wolof', couleur: Couleurs.baobab, onTap: () => _choisirLangue(Langue.wo))),
                const SizedBox(height: 20),
                Expanded(child: GrosBouton(icone: Icons.record_voice_over_outlined, libelle: 'Français', couleur: Couleurs.indigo, onTap: () => _choisirLangue(Langue.fr))),
              ])
            : Column(children: [
                Expanded(
                  child: GrosBouton(
                    icone: Icons.hearing_rounded,
                    libelle: session.t('je_prefere_ecouter'),
                    couleur: Couleurs.ocre,
                    onTap: () => _choisirMode(true),
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: GrosBouton(
                    icone: Icons.visibility_rounded,
                    libelle: session.t('je_prefere_lire'),
                    couleur: Couleurs.indigo,
                    onTap: () => _choisirMode(false),
                  ),
                ),
              ]),
      ),
    );
  }
}
