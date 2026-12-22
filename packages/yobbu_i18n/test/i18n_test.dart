import 'package:flutter_test/flutter_test.dart';
import 'package:yobbu_i18n/yobbu_i18n.dart';

void main() {
  test('chaque texte existe en français et en wolof', () {
    for (final cle in Textes.cles) {
      expect(Textes.t(cle, Langue.fr), isNot(cle), reason: cle);
      expect(Textes.t(cle, Langue.wo), isNotEmpty, reason: cle);
    }
  });

  test('chaque consigne a un texte dans les deux langues et un chemin audio', () {
    for (final c in Consigne.values) {
      expect(c.texteFr, isNotEmpty);
      expect(c.texteWo, isNotEmpty);
      expect(c.chemin(Langue.wo), 'assets/audio/wo/${c.name}.m4a');
    }
  });

  test('un montant se découpe en morceaux audio', () {
    expect(clipsMontant(750), ['n_700', 'n_50', 'fcfa']);
    expect(clipsMontant(1000), ['n_1', 'mille', 'fcfa']);
    expect(clipsMontant(12750), ['n_12', 'mille', 'n_700', 'n_50', 'fcfa']);
    expect(clipsMontant(2010), ['n_2', 'mille', 'n_50', 'fcfa'], reason: 'arrondi aux 50 FCFA supérieurs');
    expect(() => clipsMontant(0), throwsArgumentError);
  });

  test('montant écrit avec des espaces', () {
    expect(formaterMontant(750), '750 FCFA');
    expect(formaterMontant(12500), '12 500 FCFA');
  });
}
