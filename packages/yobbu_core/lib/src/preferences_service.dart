import 'package:yobbu_i18n/yobbu_i18n.dart';
import 'config.dart';

/// Langue et mode « Je préfère écouter » (EF-ACC-12), gardés dans le profil.
/// Le fait d'avoir déjà choisi sur CE téléphone est gardé par l'application (shared_preferences).
class Preferences {
  const Preferences({required this.langue, required this.guidageVocal});

  final Langue langue;
  final bool guidageVocal;
}

class PreferencesService {
  Future<Preferences> lire() async {
    final db = Config.client;
    final p = await db.from('profils').select('langue, guidage_vocal').eq('id', db.auth.currentUser!.id).single();
    return Preferences(
      langue: Langue.depuisCode(p['langue'] as String?),
      guidageVocal: p['guidage_vocal'] as bool? ?? false,
    );
  }

  Future<void> enregistrer(Langue langue, bool guidageVocal) =>
      Config.client.rpc('mettre_preferences', params: {'p_langue': langue.name, 'p_guidage_vocal': guidageVocal});
}
