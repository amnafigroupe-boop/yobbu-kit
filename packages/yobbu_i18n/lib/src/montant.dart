import 'langue.dart';

/// Découpe un montant en petits fichiers audio enregistrés, pour l'annoncer à voix haute (EF-ACC-08).
///
/// Les prix Yobbu sont arrondis aux 50 FCFA. Un montant se lit donc toujours avec :
///   * le nombre de milliers (n_1 à n_99), suivi de « mille »
///   * les centaines (n_100 à n_900)
///   * éventuellement « 50 » (n_50)
///   * « FCFA »
/// Exemple : 12 750 → n_12, mille, n_700, n_50, fcfa. Il faut environ 111 enregistrements par langue.
///
/// À valider avec Sokhna Mame Fatim : en wolof, beaucoup de gens comptent l'argent en « dërëm »
/// (1 dërëm = 5 FCFA). Si c'est plus clair pour nos clients, on enregistre chaque fichier sous sa forme
/// en dërëm : le découpage ne change pas, seule la voix change.
List<String> clipsMontant(int fcfa) {
  if (fcfa <= 0 || fcfa >= 100000) {
    throw ArgumentError.value(fcfa, 'fcfa', 'doit être entre 1 et 99 999 FCFA');
  }
  final arrondi = ((fcfa + 49) ~/ 50) * 50;
  final clips = <String>[];
  final milliers = arrondi ~/ 1000;
  final reste = arrondi % 1000;
  if (milliers > 0) {
    clips
      ..add('n_$milliers')
      ..add('mille');
  }
  final centaines = reste ~/ 100;
  if (centaines > 0) clips.add('n_${centaines * 100}');
  if (reste % 100 == 50) clips.add('n_50');
  clips.add('fcfa');
  return clips;
}

/// Chemin du fichier audio d'un morceau de montant.
String cheminClip(String clip, Langue langue) => 'assets/audio/${langue.name}/nombres/$clip.m4a';

/// Écrit un montant avec des espaces entre les milliers : 12500 → « 12 500 FCFA ».
String formaterMontant(int fcfa) {
  final s = fcfa.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ' ');
  return '$s FCFA';
}
