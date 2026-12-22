import 'package:flutter/material.dart';
import 'package:yobbu_core/yobbu_core.dart';
import 'package:yobbu_ui/yobbu_ui.dart';
import '../main.dart';

/// Pendant la course : UN seul gros bouton pour l'étape suivante, avec son icône,
/// et le bouton vert pour appeler le client.
class EcranCoursePartenaire extends StatefulWidget {
  const EcranCoursePartenaire({super.key, required this.courseId});

  final String courseId;

  @override
  State<EcranCoursePartenaire> createState() => _EcranCoursePartenaireState();
}

class _EcranCoursePartenaireState extends State<EcranCoursePartenaire> {
  final _service = PartenaireService();
  final _courses = CourseService();
  SuiviCourse? _suivi;
  String? _telephoneClient;

  static const _suivante = <StatutCourse, (String, IconData, String)>{
    StatutCourse.acceptee: ('arrivee', Icons.where_to_vote_rounded, 'je_suis_arrive'),
    StatutCourse.arrivee: ('en_cours', Icons.airline_seat_recline_normal_rounded, 'client_a_bord'),
    StatutCourse.enCours: ('terminee', Icons.flag_rounded, 'terminer'),
  };

  @override
  void initState() {
    super.initState();
    _relire();
  }

  Future<void> _relire() async {
    final s = await _courses.suivi(widget.courseId);
    final tel = await Config.client.rpc('telephone_client', params: {'p_course': widget.courseId}) as String?;
    setState(() {
      _suivi = s;
      _telephoneClient = tel;
    });
  }

  Future<void> _avancer() async {
    final etape = _suivante[_suivi!.statut]!;
    await _service.avancer(widget.courseId, etape.$1);
    await _relire();
  }

  @override
  Widget build(BuildContext context) {
    final s = _suivi;
    if (s == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final etape = _suivante[s.statut];
    return Scaffold(
      appBar: AppBar(title: const Text('Yobbu Partenaire')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          MontantAffiche(fcfa: s.prix, onEcouter: () => session.voix.montant(s.prix)),
          const SizedBox(height: 16),
          Expanded(
            child: etape == null
                ? GrosBouton(
                    icone: Icons.check_circle_rounded,
                    libelle: 'OK',
                    couleur: Couleurs.valider,
                    hauteur: double.infinity,
                    onTap: () => Navigator.pop(context),
                  )
                : GrosBouton(
                    icone: etape.$2,
                    libelle: session.t(etape.$3),
                    couleur: Couleurs.ocre,
                    hauteur: double.infinity,
                    onTap: _avancer,
                  ),
          ),
          const SizedBox(height: 16),
          if (_telephoneClient != null && etape != null) BoutonAppeler(telephone: _telephoneClient!, libelle: session.t('appeler')),
        ]),
      ),
    );
  }
}
