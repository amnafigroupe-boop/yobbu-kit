import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';

/// Connexion par numéro de téléphone et code SMS, sans mot de passe (EF-ACC-04).
class AuthService {
  SupabaseClient get _db => Config.client;

  bool get estConnecte => _db.auth.currentSession != null;

  /// « 77 123 45 67 » → « +221771234567 »
  static String normaliser(String brut) {
    var n = brut.replaceAll(RegExp(r'[\s.\-()]'), '');
    if (n.startsWith('00')) n = '+${n.substring(2)}';
    if (!n.startsWith('+')) n = n.startsWith('221') ? '+$n' : '+221$n';
    return n;
  }

  Future<void> envoyerCode(String telephone) => _db.auth.signInWithOtp(phone: normaliser(telephone));

  Future<void> verifierCode(String telephone, String code) =>
      _db.auth.verifyOTP(phone: normaliser(telephone), token: code, type: OtpType.sms);

  Future<void> deconnecter() => _db.auth.signOut();
}
