import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yobbu_core/yobbu_core.dart';
import 'package:yobbu_i18n/yobbu_i18n.dart';
import 'package:yobbu_ui/yobbu_ui.dart';
import '../main.dart';

/// Connexion par numéro + code SMS, comme côté client (EF-ACC-04).
class EcranConnexion extends StatefulWidget {
  const EcranConnexion({super.key, required this.onConnecte});

  final VoidCallback onConnecte;

  @override
  State<EcranConnexion> createState() => _EcranConnexionState();
}

class _EcranConnexionState extends State<EcranConnexion> {
  final _auth = AuthService();
  final _numero = TextEditingController();
  final _code = TextEditingController();
  bool _codeEnvoye = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => session.voix.consigne(Consigne.entrerNumero));
  }

  Future<void> _suivant() async {
    if (!_codeEnvoye) {
      await _auth.envoyerCode(_numero.text);
      setState(() => _codeEnvoye = true);
      session.voix.consigne(Consigne.entrerCode);
    } else {
      await _auth.verifierCode(_numero.text, _code.text);
      widget.onConnecte();
    }
  }

  @override
  Widget build(BuildContext context) {
    final grand = Theme.of(context).textTheme.headlineMedium;
    return Scaffold(
      appBar: AppBar(title: const Text('Yobbu Partenaire'), actions: [
        BoutonHautParleur(onTap: () => session.voix.consigne(_codeEnvoye ? Consigne.entrerCode : Consigne.entrerNumero)),
      ]),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const Icon(Icons.two_wheeler_rounded, size: 96, color: Couleurs.ocre),
          const SizedBox(height: 24),
          _codeEnvoye
              ? TextField(
                  controller: _code,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                  style: grand?.copyWith(letterSpacing: 12),
                  textAlign: TextAlign.center,
                  onChanged: (v) {
                    if (v.length == 6) _suivant();
                  },
                )
              : TextField(
                  controller: _numero,
                  keyboardType: TextInputType.phone,
                  style: grand,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(prefixText: '+221 ', hintText: session.t('votre_numero')),
                ),
          const Spacer(),
          ElevatedButton.icon(
            onPressed: _suivant,
            icon: const Icon(Icons.arrow_forward_rounded, size: 36),
            label: Text(session.t('confirmer')),
            style: ElevatedButton.styleFrom(backgroundColor: Couleurs.valider, foregroundColor: Colors.white),
          ),
        ]),
      ),
    );
  }
}
