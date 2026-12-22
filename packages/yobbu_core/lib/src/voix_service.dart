import 'package:just_audio/just_audio.dart';
import 'package:yobbu_i18n/yobbu_i18n.dart';

/// Joue les consignes et les montants avec une voix humaine enregistrée (EF-ACC-01, EF-ACC-08).
/// Les fichiers sont dans l'application : ça marche sans réseau (ENF-24).
class VoixService {
  VoixService({this.langue = Langue.wo});

  Langue langue;
  final _lecteur = AudioPlayer();

  Stream<bool> get enLecture => _lecteur.playingStream;

  Future<void> consigne(Consigne c) async {
    try {
      await _lecteur.setAsset(c.chemin(langue), package: 'yobbu_i18n');
      await _lecteur.play();
    } catch (_) {
      // Fichier pas encore enregistré : on ne bloque jamais l'utilisateur pour une voix manquante.
    }
  }

  /// « Le prix est de » puis le montant, morceau par morceau.
  Future<void> montant(int fcfa) async {
    try {
      final sources = <AudioSource>[
        AudioSource.asset(Consigne.prix.chemin(langue), package: 'yobbu_i18n'),
        for (final clip in clipsMontant(fcfa)) AudioSource.asset(cheminClip(clip, langue), package: 'yobbu_i18n'),
      ];
      await _lecteur.setAudioSource(ConcatenatingAudioSource(children: sources));
      await _lecteur.play();
    } catch (_) {}
  }

  /// Son court qui annonce une nouvelle offre au partenaire.
  Future<void> sonnerie() async {
    try {
      await _lecteur.setAsset('assets/audio/sonnerie.m4a', package: 'yobbu_i18n');
      await _lecteur.play();
    } catch (_) {}
  }

  Future<void> arreter() => _lecteur.stop();

  Future<void> liberer() => _lecteur.dispose();
}
