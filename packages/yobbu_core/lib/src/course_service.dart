import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'config.dart';
import 'modeles.dart';

/// Côté client : estimer, commander, suivre, annuler. Les prix viennent toujours du serveur.
class CourseService {
  SupabaseClient get _db => Config.client;

  Future<int> estimer({required double depLon, required double depLat, required double arrLon, required double arrLat}) async {
    final r = await _db.functions.invoke('estimer_course', body: {
      'depart': {'lon': depLon, 'lat': depLat},
      'arrivee': {'lon': arrLon, 'lat': arrLat},
    });
    final data = r.data as Map<String, dynamic>;
    if (data['erreur'] != null) throw Exception(data['erreur']);
    return (data['prix'] as num).toInt();
  }

  /// La clé d'idempotence évite une course en double si le réseau coupe (ENF-08).
  Future<String> commander({
    required double depLon,
    required double depLat,
    required double arrLon,
    required double arrLat,
    String? departTexte,
    String? arriveeTexte,
  }) async {
    final r = await _db.functions.invoke('creer_course', body: {
      'depart': {'lon': depLon, 'lat': depLat},
      'arrivee': {'lon': arrLon, 'lat': arrLat},
      'depart_texte': departTexte,
      'arrivee_texte': arriveeTexte,
      'cle': const Uuid().v4(),
    });
    final data = r.data as Map<String, dynamic>;
    if (data['erreur'] != null) throw Exception(data['erreur']);
    return data['id'] as String;
  }

  Future<SuiviCourse?> suivi(String courseId) async {
    final r = await _db.rpc('suivi_course', params: {'p_course': courseId});
    return r == null ? null : SuiviCourse.fromJson(r as Map<String, dynamic>);
  }

  /// Suit la course en direct : à chaque changement de la ligne, on relit le suivi complet.
  Stream<SuiviCourse> suivre(String courseId) {
    final controleur = StreamController<SuiviCourse>();
    Future<void> relire() async {
      final s = await suivi(courseId);
      if (s != null && !controleur.isClosed) controleur.add(s);
    }

    final canal = _db
        .channel('course-$courseId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'courses',
          filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'id', value: courseId),
          callback: (_) => relire(),
        )
        .subscribe();
    // La position du chauffeur change sans modifier la course : on relit aussi toutes les 8 secondes (ENF-02).
    final minuteur = Timer.periodic(const Duration(seconds: 8), (_) => relire());
    relire();
    controleur.onCancel = () {
      minuteur.cancel();
      _db.removeChannel(canal);
    };
    return controleur.stream;
  }

  Future<void> annuler(String courseId, {String? motif}) =>
      _db.rpc('annuler_course', params: {'p_course': courseId, 'p_motif': motif});

  Future<List<Lieu>> mesLieux() async {
    final rows = await _db.rpc('mes_lieux') as List<dynamic>;
    return rows
        .map((r) => Lieu(
              id: r['id'] as String,
              libelle: r['libelle'] as String,
              icone: r['icone'] as String,
              lon: (r['lon'] as num).toDouble(),
              lat: (r['lat'] as num).toDouble(),
            ))
        .toList();
  }
}
