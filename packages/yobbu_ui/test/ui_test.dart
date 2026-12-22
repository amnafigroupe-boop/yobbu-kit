import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yobbu_ui/yobbu_ui.dart';

void main() {
  testWidgets('la barre met annuler (rouge) à gauche et valider (vert) à droite', (tester) async {
    var valide = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: BarreValiderAnnuler(
          onValider: () => valide = true,
          onAnnuler: () {},
          libelleValider: 'Confirmer',
          libelleAnnuler: 'Annuler',
        ),
      ),
    ));
    final gauche = tester.getCenter(find.text('Annuler')).dx;
    final droite = tester.getCenter(find.text('Confirmer')).dx;
    expect(gauche < droite, isTrue);
    await tester.tap(find.text('Confirmer'));
    expect(valide, isTrue);
  });

  test('chaque lieu a une icône, un lieu inconnu prend celle de « autre »', () {
    expect(IconeLieu.icone('marche'), Icons.storefront_rounded);
    expect(IconeLieu.icone('inconnu'), IconeLieu.icone('autre'));
  });
}
