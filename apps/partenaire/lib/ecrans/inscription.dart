import 'package:flutter/material.dart';
import 'package:yobbu_core/yobbu_core.dart';
import 'package:yobbu_ui/yobbu_ui.dart';
import '../main.dart';

/// Inscription : choisir son véhicule en touchant son image, puis la plaque.
/// Si le partenaire ne sait pas écrire, l'agent Yobbu remplit la plaque lors de la validation.
class EcranInscription extends StatefulWidget {
  const EcranInscription({super.key, required this.onInscrit});

  final VoidCallback onInscrit;

  @override
  State<EcranInscription> createState() => _EcranInscriptionState();
}

class _EcranInscriptionState extends State<EcranInscription> {
  final _plaque = TextEditingController();
  String _vehicule = 'moto';

  Widget _choix(String type, IconData icone) => Expanded(
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: GrosBouton(
            icone: icone,
            libelle: '',
            hauteur: 120,
            couleur: _vehicule == type ? Couleurs.ocre : Couleurs.indigo.withValues(alpha: 0.5),
            onTap: () => setState(() => _vehicule = type),
          ),
        ),
      );

  Future<void> _valider() async {
    await PartenaireService().inscrire(_plaque.text.isEmpty ? 'A COMPLETER' : _plaque.text, _vehicule);
    widget.onInscrit();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yobbu Partenaire')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Row(children: [_choix('moto', Icons.two_wheeler_rounded), _choix('velo', Icons.pedal_bike_rounded), _choix('voiture', Icons.directions_car_rounded)]),
          const SizedBox(height: 20),
          TextField(
            controller: _plaque,
            textCapitalization: TextCapitalization.characters,
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(prefixIcon: Icon(Icons.pin_rounded, size: 36), hintText: 'DK-0000-A'),
          ),
          const Spacer(),
          ElevatedButton.icon(
            onPressed: _valider,
            icon: const Icon(Icons.check_rounded, size: 36),
            label: Text(session.t('confirmer')),
            style: ElevatedButton.styleFrom(backgroundColor: Couleurs.valider, foregroundColor: Colors.white),
          ),
        ]),
      ),
    );
  }
}
