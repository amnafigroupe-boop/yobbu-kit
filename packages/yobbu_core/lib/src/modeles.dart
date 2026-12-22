/// Statuts d'une course, identiques à l'enum `statut_course` de la base.
enum StatutCourse {
  recherche,
  aucunPartenaire,
  acceptee,
  arrivee,
  enCours,
  terminee,
  annulee;

  static StatutCourse depuis(String s) => switch (s) {
        'recherche' => recherche,
        'aucun_partenaire' => aucunPartenaire,
        'acceptee' => acceptee,
        'arrivee' => arrivee,
        'en_cours' => enCours,
        'terminee' => terminee,
        _ => annulee,
      };

  bool get estActive => this == recherche || this == acceptee || this == arrivee || this == enCours;
}

class PartenaireSuivi {
  const PartenaireSuivi({
    required this.nom,
    required this.telephone,
    required this.plaque,
    this.photoUrl,
    this.lon,
    this.lat,
  });

  final String nom;
  final String telephone;
  final String plaque;
  final String? photoUrl;
  final double? lon;
  final double? lat;

  factory PartenaireSuivi.fromJson(Map<String, dynamic> j) => PartenaireSuivi(
        nom: j['nom'] as String? ?? '',
        telephone: j['telephone'] as String? ?? '',
        plaque: j['plaque'] as String? ?? '',
        photoUrl: j['photo_url'] as String?,
        lon: (j['lon'] as num?)?.toDouble(),
        lat: (j['lat'] as num?)?.toDouble(),
      );
}

/// Ce que renvoie la fonction `suivi_course` de la base.
class SuiviCourse {
  const SuiviCourse({required this.id, required this.statut, required this.prix, this.partenaire});

  final String id;
  final StatutCourse statut;
  final int prix;
  final PartenaireSuivi? partenaire;

  factory SuiviCourse.fromJson(Map<String, dynamic> j) => SuiviCourse(
        id: j['id'] as String,
        statut: StatutCourse.depuis(j['statut'] as String),
        prix: (j['prix'] as num).toInt(),
        partenaire: j['partenaire'] == null ? null : PartenaireSuivi.fromJson(j['partenaire'] as Map<String, dynamic>),
      );
}

/// Un lieu favori du client, reconnaissable à son icône (EF-ACC-03).
class Lieu {
  const Lieu({required this.id, required this.libelle, required this.icone, required this.lon, required this.lat});

  final String id;
  final String libelle;
  final String icone;
  final double lon;
  final double lat;
}

/// Une offre de course reçue par le partenaire (15 secondes pour répondre).
class Offre {
  const Offre({required this.id, required this.courseId, required this.expireLe});

  final String id;
  final String courseId;
  final DateTime expireLe;

  factory Offre.fromJson(Map<String, dynamic> j) => Offre(
        id: j['id'] as String,
        courseId: j['course_id'] as String,
        expireLe: DateTime.parse(j['expire_le'] as String),
      );

  int secondesRestantes(DateTime maintenant) => expireLe.difference(maintenant).inSeconds.clamp(0, 15);
}
