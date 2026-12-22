import 'dart:async';
import 'package:flutter/material.dart';
import 'package:yobbu_core/yobbu_core.dart';
import 'package:yobbu_i18n/yobbu_i18n.dart';
import 'package:yobbu_ui/yobbu_ui.dart';
import '../main.dart';

/// Suivi : une grande icône et une couleur par étape, la voix annonce chaque changement,
/// et le bouton vert appelle le chauffeur (EF-ACC-05).
class EcranSuiviCourse extends StatefulWidget {
  const EcranSuiviCourse({super.key, required this.courseId});

  final String courseId;

  @override
  State<EcranSuiviCourse> createState() => _EcranSuiviCourseState();
}

class _EcranSuiviCourseState extends State<EcranSuiviCourse> {
  final _courses = CourseService();
  StreamSubscription<SuiviCourse>? _abonnement;
  SuiviCourse? _suivi;

  static const _etapes = <StatutCourse, (IconData, Color, String, Consigne)>{
    StatutCourse.recherche: (Icons.search_rounded, Couleurs.soleil, 'recherche', Consigne.recherche),
    StatutCourse.aucunPartenaire: (Icons.sentiment_dissatisfied_rounded, Couleurs.annuler, 'aucun_chauffeur', Consigne.aucunChauffeur),
    StatutCourse.acceptee: (Icons.two_wheeler_rounded, Couleurs.ocre, 'chauffeur_en_route', Consigne.chauffeurEnRoute),
    StatutCourse.arrivee: (Icons.where_to_vote_rounded, Couleurs.valider, 'chauffeur_arrive', Consigne.chauffeurArrive),
    StatutCourse.enCours: (Icons.route_rounded, Couleurs.indigo, 'en_route', Consigne.chauffeurArrive),
    StatutCourse.terminee: (Icons.check_circle_rounded, Couleurs.valider, 'course_terminee', Consigne.courseTerminee),
    StatutCourse.annulee: (Icons.cancel_rounded, Couleurs.annuler, 'annuler', Consigne.aucunChauffeur),
  };

  @override
  void initState() {
    super.initState();
    _abonnement = _courses.suivre(widget.courseId).listen((s) {
      final ancien = _suivi?.statut;
      setState(() => _suivi = s);
      // Chaque nouvelle étape est annoncée, même en mode lecture : on ne regarde pas son écran sur la route
      if (s.statut != ancien && s.statut != StatutCourse.enCours) session.voix.consigne(_etapes[s.statut]!.$4);
    });
  }

  @override
  void dispose() {
    _abonnement?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = _suivi;
    final etape = _etapes[s?.statut ?? StatutCourse.recherche]!;
    return Scaffold(
      appBar: AppBar(title: const Text('Yobbu'), actions: [
        BoutonHautParleur(onTap: () => session.voix.consigne(etape.$4)),
      ]),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          const Spacer(),
          CircleAvatar(radius: 80, backgroundColor: etape.$2, child: Icon(etape.$1, size: 96, color: Colors.white)),
          const SizedBox(height: 16),
          Text(session.t(etape.$3), style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
          if (s?.partenaire != null) ...[
            const SizedBox(height: 16),
            Text('${s!.partenaire!.nom} · ${s.partenaire!.plaque}', style: Theme.of(context).textTheme.titleLarge),
          ],
          if (s != null) ...[
            const SizedBox(height: 12),
            MontantAffiche(fcfa: s.prix, onEcouter: () => session.voix.montant(s.prix)),
          ],
          const Spacer(),
          if (s?.partenaire != null)
            BoutonAppeler(telephone: s!.partenaire!.telephone, libelle: session.t('appeler'))
          else
            BoutonAppeler(telephone: Config.telephoneAide, libelle: session.t('appeler_aide'), icone: Icons.support_agent),
          const SizedBox(height: 12),
          if (s != null && (s.statut == StatutCourse.recherche || s.statut == StatutCourse.acceptee))
            OutlinedButton.icon(
              onPressed: () => _courses.annuler(widget.courseId),
              icon: const Icon(Icons.close_rounded, color: Couleurs.annuler, size: 32),
              label: Text(session.t('annuler'), style: const TextStyle(color: Couleurs.annuler, fontSize: 20)),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(hauteurBouton)),
            ),
          if (s != null && !s.statut.estActive)
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.home_rounded, size: 32),
              label: const Text('OK'),
            ),
        ]),
      ),
    );
  }
}
