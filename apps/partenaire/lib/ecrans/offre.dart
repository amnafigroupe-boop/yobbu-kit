import 'dart:async';
import 'package:flutter/material.dart';
import 'package:yobbu_core/yobbu_core.dart';
import 'package:yobbu_i18n/yobbu_i18n.dart';
import 'package:yobbu_ui/yobbu_ui.dart';
import '../main.dart';
import 'course_partenaire.dart';

/// Nouvelle offre en plein écran (EF-ACC-09) : une sonnerie, la voix annonce le prix,
/// un compte à rebours de 15 secondes, et deux moitiés d'écran — rouge refuser, vert accepter.
class EcranOffre extends StatefulWidget {
  const EcranOffre({super.key, required this.offre});

  final Offre offre;

  @override
  State<EcranOffre> createState() => _EcranOffreState();
}

class _EcranOffreState extends State<EcranOffre> {
  final _service = PartenaireService();
  Map<String, dynamic>? _course;
  late int _secondes = widget.offre.secondesRestantes(DateTime.now());
  Timer? _minuteur;

  @override
  void initState() {
    super.initState();
    _annoncer();
    _minuteur = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _secondes = widget.offre.secondesRestantes(DateTime.now()));
      if (_secondes == 0) _fermer();
    });
  }

  Future<void> _annoncer() async {
    await session.voix.sonnerie();
    final c = await _service.course(widget.offre.courseId);
    if (!mounted) return;
    setState(() => _course = c);
    await session.voix.consigne(Consigne.nouvelleOffre);
    session.voix.montant((c['prix_estime'] as num).toInt());
  }

  void _fermer() {
    _minuteur?.cancel();
    session.voix.arreter();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _repondre(bool accepte) async {
    _minuteur?.cancel();
    await _service.repondre(widget.offre.id, accepte);
    if (!mounted) return;
    if (accepte) {
      session.voix.consigne(Consigne.offreAcceptee);
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => EcranCoursePartenaire(courseId: widget.offre.courseId)));
    } else {
      _fermer();
    }
  }

  @override
  void dispose() {
    _minuteur?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prix = (_course?['prix_estime'] as num?)?.toInt();
    return Scaffold(
      backgroundColor: Couleurs.indigo,
      body: SafeArea(
        child: Column(children: [
          const SizedBox(height: 24),
          const Icon(Icons.notifications_active_rounded, size: 80, color: Couleurs.soleil),
          Text('$_secondes', style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w800, color: Colors.white)),
          if (prix != null)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Couleurs.creme, borderRadius: BorderRadius.circular(16)),
              child: MontantAffiche(fcfa: prix, onEcouter: () => session.voix.montant(prix)),
            ),
          // Chaque bouton occupe la moitié de l'écran : impossible de le manquer en roulant
          Expanded(
            child: BarreValiderAnnuler(
              hauteur: double.infinity,
              libelleValider: session.t('accepter'),
              libelleAnnuler: session.t('refuser'),
              onValider: () => _repondre(true),
              onAnnuler: () => _repondre(false),
            ),
          ),
        ]),
      ),
    );
  }
}
