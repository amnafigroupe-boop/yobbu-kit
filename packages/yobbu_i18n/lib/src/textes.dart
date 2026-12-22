import 'langue.dart';

/// Textes courts affichés à l'écran. Ils accompagnent toujours une icône et une voix :
/// aucun écran ne doit dépendre seulement du texte (EF-ACC-02).
///
/// Les textes en wolof sont à faire relire par Sokhna Mame Fatim avant chaque version.
class Textes {
  Textes._();

  static const Map<String, Map<Langue, String>> _textes = {
    'moto': {Langue.fr: 'Moto', Langue.wo: 'Moto'},
    'repas': {Langue.fr: 'Repas', Langue.wo: 'Lekk'},
    'confirmer': {Langue.fr: 'Confirmer', Langue.wo: 'Dëggal'},
    'annuler': {Langue.fr: 'Annuler', Langue.wo: 'Neenal'},
    'accepter': {Langue.fr: 'Accepter', Langue.wo: 'Nangu'},
    'refuser': {Langue.fr: 'Refuser', Langue.wo: 'Bañ'},
    'appeler': {Langue.fr: 'Appeler', Langue.wo: 'Woote'},
    'appeler_aide': {Langue.fr: 'Appeler Yobbu', Langue.wo: 'Woo Yobbu'},
    'ecouter': {Langue.fr: 'Écouter', Langue.wo: 'Déglu'},
    'je_prefere_ecouter': {Langue.fr: 'Je préfère écouter', Langue.wo: 'Dama bëgg déglu'},
    'je_prefere_lire': {Langue.fr: 'Je préfère lire', Langue.wo: 'Dama bëgg jàng'},
    'ma_position': {Langue.fr: 'Ma position', Langue.wo: 'Fi ma nekk'},
    'ou_allez_vous': {Langue.fr: 'Où allez-vous ?', Langue.wo: 'Fan ngay dem ?'},
    'prix': {Langue.fr: 'Prix', Langue.wo: 'Njëg'},
    'votre_numero': {Langue.fr: 'Votre numéro', Langue.wo: 'Sa nimero'},
    'code_sms': {Langue.fr: 'Code reçu par SMS', Langue.wo: 'Kood bi ñu la yónne'},
    'recherche': {Langue.fr: 'On cherche un chauffeur', Langue.wo: 'Ñu ngi seet dawalkat'},
    'chauffeur_en_route': {Langue.fr: 'Le chauffeur arrive', Langue.wo: 'Dawalkat bi ngi ñëw'},
    'chauffeur_arrive': {Langue.fr: 'Le chauffeur est là', Langue.wo: 'Dawalkat bi agsi na'},
    'en_route': {Langue.fr: 'En route', Langue.wo: 'Ñu ngi dem'},
    'course_terminee': {Langue.fr: 'Course terminée', Langue.wo: 'Yoon wi jeex na'},
    'aucun_chauffeur': {Langue.fr: 'Aucun chauffeur libre', Langue.wo: 'Amul dawalkat bu wàcc'},
    'nouvelle_offre': {Langue.fr: 'Nouvelle course', Langue.wo: 'Yoon wu bees'},
    'en_ligne': {Langue.fr: 'En ligne', Langue.wo: 'Maa ngi liggéey'},
    'hors_ligne': {Langue.fr: 'Hors ligne', Langue.wo: 'Noppi naa'},
    'je_suis_arrive': {Langue.fr: 'Je suis arrivé', Langue.wo: 'Agsi naa'},
    'client_a_bord': {Langue.fr: 'Client à bord', Langue.wo: 'Kiliyaan bi yéeg na'},
    'terminer': {Langue.fr: 'Terminer', Langue.wo: 'Jeexal'},
    'lieu_maison': {Langue.fr: 'Maison', Langue.wo: 'Kër'},
    'lieu_travail': {Langue.fr: 'Travail', Langue.wo: 'Liggéeyukaay'},
    'lieu_marche': {Langue.fr: 'Marché', Langue.wo: 'Marse'},
    'lieu_mosquee': {Langue.fr: 'Mosquée', Langue.wo: 'Jumaa'},
    'lieu_ecole': {Langue.fr: 'École', Langue.wo: 'Lekool'},
    'lieu_sante': {Langue.fr: 'Santé', Langue.wo: 'Raglu'},
    'lieu_autre': {Langue.fr: 'Autre', Langue.wo: 'Beneen'},
  };

  /// Toutes les clés connues (utile pour les tests et l'outil de relecture).
  static Iterable<String> get cles => _textes.keys;

  /// Le texte d'une clé dans une langue. Une clé inconnue s'affiche telle quelle, pour la repérer vite.
  static String t(String cle, Langue langue) => _textes[cle]?[langue] ?? cle;
}
