import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yobbu_core/yobbu_core.dart';
import 'package:yobbu_i18n/yobbu_i18n.dart';
import 'package:yobbu_ui/yobbu_ui.dart';
import '../main.dart';

/// Connexion sans mot de passe : numéro, puis code SMS qui se remplit tout seul (EF-ACC-04).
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
  bool _occupe = false;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    // Premier contact : la voix se présente en wolof avant tout choix
    WidgetsBinding.instance.addPostFrameCallback((_) => session.voix.consigne(Consigne.entrerNumero));
  }

  Future<void> _suivant() async {
    setState(() {
      _occupe = true;
      _erreur = null;
    });
    try {
      if (!_codeEnvoye) {
        await _auth.envoyerCode(_numero.text);
        setState(() => _codeEnvoye = true);
        session.voix.consigne(Consigne.entrerCode);
      } else {
        await _auth.verifierCode(_numero.text, _code.text);
        widget.onConnecte();
      }
    } catch (e) {
      setState(() => _erreur = '⚠️');
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final grand = Theme.of(context).textTheme.headlineMedium;
    return Scaffold(
      appBar: AppBar(title: const Text('Yobbu'), actions: [
        BoutonHautParleur(
          onTap: () => session.voix.consigne(_codeEnvoye ? Consigne.entrerCode : Consigne.entrerNumero),
        ),
      ]),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Icon(_codeEnvoye ? Icons.sms_rounded : Icons.phone_android_rounded, size: 96, color: Couleurs.indigo),
          const SizedBox(height: 24),
          if (!_codeEnvoye)
            TextField(
              controller: _numero,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              style: grand,
              textAlign: TextAlign.center,
              decoration: InputDecoration(prefixText: '+221 ', hintText: Textes.t('votre_numero', session.langue)),
            )
          else
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
              style: grand?.copyWith(letterSpacing: 12),
              textAlign: TextAlign.center,
              onChanged: (v) {
                if (v.length == 6) _suivant(); // pas besoin d'appuyer : le code complet suffit
              },
            ),
          if (_erreur != null) Padding(padding: const EdgeInsets.all(12), child: Text(_erreur!, style: grand)),
          const Spacer(),
          ElevatedButton.icon(
            onPressed: _occupe ? null : _suivant,
            icon: const Icon(Icons.arrow_forward_rounded, size: 36),
            label: Text(Textes.t('confirmer', session.langue)),
            style: ElevatedButton.styleFrom(backgroundColor: Couleurs.valider, foregroundColor: Colors.white),
          ),
        ]),
      ),
    );
  }
}
