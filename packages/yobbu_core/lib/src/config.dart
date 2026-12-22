import 'package:supabase_flutter/supabase_flutter.dart';

/// Réglages passés au lancement :
/// flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=... --dart-define=TELEPHONE_AIDE=...
class Config {
  Config._();

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: 'http://10.0.2.2:54321');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Numéro du service client Yobbu, affiché sur le bouton « Appeler Yobbu » (EF-ACC-05).
  static const telephoneAide = String.fromEnvironment('TELEPHONE_AIDE', defaultValue: '+221330000000');

  static Future<void> initialiser() async {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }

  static SupabaseClient get client => Supabase.instance.client;
}
