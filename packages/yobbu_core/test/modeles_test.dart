import 'package:flutter_test/flutter_test.dart';
import 'package:yobbu_core/yobbu_core.dart';

void main() {
  test('le suivi se lit depuis la réponse de suivi_course', () {
    final s = SuiviCourse.fromJson({
      'id': 'c1',
      'statut': 'acceptee',
      'prix': 750,
      'partenaire': {'nom': 'Moussa', 'telephone': '+221772222222', 'plaque': 'DK-1111-A', 'lon': -17.44, 'lat': 14.68},
    });
    expect(s.statut, StatutCourse.acceptee);
    expect(s.statut.estActive, isTrue);
    expect(s.partenaire!.telephone, '+221772222222');
  });

  test('statut inconnu = annulée, aucun_partenaire bien lu', () {
    expect(StatutCourse.depuis('aucun_partenaire'), StatutCourse.aucunPartenaire);
    expect(StatutCourse.depuis('???'), StatutCourse.annulee);
  });

  test('numéro normalisé', () {
    expect(AuthService.normaliser('77 123 45 67'), '+221771234567');
    expect(AuthService.normaliser('00221771234567'), '+221771234567');
  });

  test('une offre ne compte jamais plus de 15 secondes', () {
    final o = Offre(id: 'o', courseId: 'c', expireLe: DateTime(2027, 1, 1, 12, 0, 15));
    expect(o.secondesRestantes(DateTime(2027, 1, 1, 12)), 15);
    expect(o.secondesRestantes(DateTime(2027, 1, 1, 12, 1)), 0);
  });
}
