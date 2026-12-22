import 'langue.dart';

/// Consignes vocales : une voix humaine enregistrée lit ce que l'écran demande (EF-ACC-01).
///
/// Chaque consigne a un fichier par langue : `assets/audio/<langue>/<nom>.m4a`.
/// Le texte sert de script pour la personne qui enregistre (voir docs/script_enregistrement_voix.md).
enum Consigne {
  bienvenue(
    'Bienvenue sur Yobbu. Appuyez sur la grande oreille pour écouter, ou sur l\'œil pour lire.',
    'Dalal ak jàmm ci Yobbu. Bësal ci nopp bu mag bi ngir déglu, walla ci bët bi ngir jàng.',
  ),
  entrerNumero(
    'Tapez votre numéro de téléphone, puis appuyez sur le bouton vert.',
    'Bindal sa nimero telefon, te bësal ci butoŋ bu wert bi.',
  ),
  entrerCode(
    'Vous allez recevoir un code par SMS. Il se remplit tout seul.',
    'Dinañu la yónne kood ci SMS. Dafay bind boppam.',
  ),
  accueil(
    'Pour une moto, appuyez sur la moto. Pour un repas, appuyez sur l\'assiette.',
    'Bu nga bëggee moto, bësal ci moto bi. Bu nga bëggee lekk, bësal ci ndab li.',
  ),
  choisirDestination(
    'Choisissez où vous allez : touchez la carte, ou un de vos lieux.',
    'Tannal fu ngay dem : laal kart bi, walla benn ci say barab.',
  ),
  confirmerPrix(
    'Voici le prix. Appuyez sur le vert pour commander, sur le rouge pour annuler.',
    'Njëg gi a ngi nii. Bësal ci wert bi ngir woo moto, ci xonq bi ngir neenal.',
  ),
  recherche(
    'Nous cherchons un chauffeur près de vous. Patientez un instant.',
    'Ñu ngi seet dawalkat bu la jege. Xaaral tuuti.',
  ),
  chauffeurEnRoute(
    'Un chauffeur a accepté. Il arrive. Vous pouvez l\'appeler avec le bouton vert.',
    'Dawalkat nangu na. Mu ngi ñëw. Mën nga ko woo ak butoŋ bu wert bi.',
  ),
  chauffeurArrive(
    'Votre chauffeur est arrivé.',
    'Sa dawalkat agsi na.',
  ),
  courseTerminee(
    'Vous êtes arrivé. Merci d\'avoir choisi Yobbu.',
    'Agsi nga. Jërëjëf ci li nga tànn Yobbu.',
  ),
  aucunChauffeur(
    'Aucun chauffeur n\'est libre pour le moment. Réessayez, ou appelez Yobbu.',
    'Amul dawalkat bu wàcc léegi. Jéemaatal, walla woo Yobbu.',
  ),
  nouvelleOffre(
    'Nouvelle course. Écoutez le prix, puis appuyez sur le vert pour accepter.',
    'Yoon wu bees. Déglul njëg gi, te bësal ci wert bi ngir nangu.',
  ),
  offreAcceptee(
    'Course acceptée. Allez chercher le client.',
    'Nangu nga yoon wi. Demal jëli kiliyaan bi.',
  ),
  prix(
    'Le prix est de',
    'Njëg gi mooy',
  );

  const Consigne(this.texteFr, this.texteWo);

  final String texteFr;
  final String texteWo;

  String texte(Langue langue) => langue == Langue.wo ? texteWo : texteFr;

  /// Chemin du fichier audio dans le paquet yobbu_i18n.
  String chemin(Langue langue) => 'assets/audio/${langue.name}/$name.m4a';
}
