import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';
import 'modeles.dart';

/// Côté partenaire : inscription, en ligne, offres, avancement de la course.
class PartenaireService {
  SupabaseClient get _db => Config.client;

  Future<void> inscrire(String plaque, String typeVehicule) => _db.from('partenaires').insert({
        'profil_id': _db.auth.currentUser!.id,
        'plaque': plaque,
        'type_vehicule': typeVehicule,
      });

  Future<Map<String, dynamic>?> monCompte() =>
      _db.from('partenaires').select().eq('profil_id', _db.auth.currentUser!.id).maybeSingle();

  Future<void> mettrePosition(double lon, double lat, {required bool enLigne}) =>
      _db.rpc('mettre_position', params: {'lon': lon, 'lat': lat, 'en_ligne': enLigne});

  /// Les nouvelles offres arrivent en direct (Realtime) : l'appli sonne et parle (EF-ACC-09).
  Stream<Offre> offres() {
    final controleur = StreamController<Offre>();
    final canal = _db
        .channel('offres-${_db.auth.currentUser!.id}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'offres',
          callback: (p) => controleur.add(Offre.fromJson(p.newRecord)),
        )
        .subscribe();
    controleur.onCancel = () => _db.removeChannel(canal);
    return controleur.stream;
  }

  Future<Map<String, dynamic>> course(String courseId) =>
      _db.from('courses').select('id, statut, prix_estime, depart_texte, arrivee_texte, client_id').eq('id', courseId).single();

  Future<void> repondre(String offreId, bool accepte) =>
      _db.rpc('repondre_offre', params: {'p_offre': offreId, 'p_accepte': accepte});

  Future<void> avancer(String courseId, String statut) =>
      _db.rpc('avancer_course', params: {'p_course': courseId, 'p_statut': statut});
}
