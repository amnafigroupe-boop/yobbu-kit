import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:yobbu_core/yobbu_core.dart';
import 'package:yobbu_ui/yobbu_ui.dart';
import '../main.dart';
import 'offre.dart';

/// Un seul gros interrupteur : vert = je travaille, rouge = je me repose.
/// En ligne, la position part toutes les 10 secondes et les offres arrivent en plein écran.
class EcranAccueilPartenaire extends StatefulWidget {
  const EcranAccueilPartenaire({super.key, required this.valide});

  final bool valide;

  @override
  State<EcranAccueilPartenaire> createState() => _EcranAccueilPartenaireState();
}

class _EcranAccueilPartenaireState extends State<EcranAccueilPartenaire> {
  final _service = PartenaireService();
  bool _enLigne = false;
  Timer? _minuteur;
  StreamSubscription<Offre>? _offres;

  Future<void> _envoyerPosition() async {
    final p = await Geolocator.getCurrentPosition();
    await _service.mettrePosition(p.longitude, p.latitude, enLigne: _enLigne);
  }

  Future<void> _basculer() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return;
    setState(() => _enLigne = !_enLigne);
    await _envoyerPosition();
    _minuteur?.cancel();
    _offres?.cancel();
    if (_enLigne) {
      _minuteur = Timer.periodic(const Duration(seconds: 10), (_) => _envoyerPosition());
      _offres = _service.offres().listen((o) {
        if (!mounted) return;
        Navigator.push(context, MaterialPageRoute(fullscreenDialog: true, builder: (_) => EcranOffre(offre: o)));
      });
    }
  }

  @override
  void dispose() {
    _minuteur?.cancel();
    _offres?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.valide) {
      // Compte en attente : une horloge et le bouton pour appeler Yobbu
      return Scaffold(
        appBar: AppBar(title: const Text('Yobbu Partenaire')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const Spacer(),
            const Icon(Icons.hourglass_top_rounded, size: 140, color: Couleurs.soleil),
            const Spacer(),
            BoutonAppeler(telephone: Config.telephoneAide, libelle: session.t('appeler_aide'), icone: Icons.support_agent),
          ]),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Yobbu Partenaire')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Expanded(
            child: GrosBouton(
              icone: _enLigne ? Icons.toggle_on_rounded : Icons.toggle_off_rounded,
              libelle: session.t(_enLigne ? 'en_ligne' : 'hors_ligne'),
              couleur: _enLigne ? Couleurs.valider : Couleurs.annuler,
              hauteur: double.infinity,
              onTap: _basculer,
            ),
          ),
          const SizedBox(height: 20),
          BoutonAppeler(telephone: Config.telephoneAide, libelle: session.t('appeler_aide'), icone: Icons.support_agent),
        ]),
      ),
    );
  }
}
