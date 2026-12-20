import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/ui/ui.dart';

import 'pump_ui.dart';

void main() {
  testWidgets('avisa ao tocar e mostra o ícone', (tester) async {
    var taps = 0;
    await tester.pumpUi(
      ChoicePill(
        label: 'Pix',
        icon: Icons.pix,
        selected: false,
        onSelected: () => taps++,
      ),
    );

    await tester.tap(find.text('Pix'));

    expect(taps, 1);
    expect(find.byIcon(Icons.pix), findsOneWidget);
  });

  testWidgets('expõe a seleção para leitores de tela', (tester) async {
    await tester.pumpUi(
      ChoicePill(label: 'Pix', selected: true, onSelected: () {}),
    );

    expect(
      tester.getSemantics(find.byType(ChoicePill)),
      isSemantics(
        label: 'Pix',
        isButton: true,
        isSelected: true,
        isInMutuallyExclusiveGroup: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
  });

  testWidgets('fica desabilitada sem onSelected', (tester) async {
    await tester.pumpUi(
      const ChoicePill(label: 'Pix', selected: false, onSelected: null),
    );

    expect(
      tester.getSemantics(find.byType(ChoicePill)),
      isSemantics(label: 'Pix', isButton: true, isEnabled: false),
    );
  });
}
