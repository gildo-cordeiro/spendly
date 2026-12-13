import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/ui/ui.dart';

import 'pump_ui.dart';

void main() {
  testWidgets('primário chama onPressed ao tocar', (tester) async {
    var taps = 0;
    await tester.pumpUi(
      SpendlyButton(label: 'Salvar', onPressed: () => taps++),
    );

    await tester.tap(find.text('Salvar'));

    expect(taps, 1);
    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('secundário usa botão contornado', (tester) async {
    await tester.pumpUi(
      SpendlyButton.secondary(label: 'Cancelar', onPressed: () {}),
    );

    expect(find.byType(OutlinedButton), findsOneWidget);
  });

  testWidgets('carregando fica desabilitado e mostra progresso', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpUi(
      SpendlyButton(label: 'Salvar', loading: true, onPressed: () => taps++),
    );

    await tester.tap(find.byType(FilledButton));

    expect(taps, 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.bySemanticsLabel('Salvar, carregando'), findsOneWidget);
  });

  testWidgets('cabe lado a lado em uma Row', (tester) async {
    await tester.pumpUi(
      Row(
        children: [
          SpendlyButton.secondary(label: 'Cancelar', onPressed: () {}),
          SpendlyButton(label: 'Salvar', onPressed: () {}),
        ],
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Cancelar'), findsOneWidget);
  });

  testWidgets('expand ocupa a largura toda', (tester) async {
    await tester.pumpUi(
      SpendlyButton(label: 'Salvar', expand: true, onPressed: () {}),
    );

    expect(
      tester.getSize(find.byType(FilledButton)).width,
      tester.getSize(find.byType(Scaffold)).width - 32,
    );
  });

  testWidgets('tem altura mínima de 48dp', (tester) async {
    await tester.pumpUi(SpendlyButton(label: 'Salvar', onPressed: () {}));

    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(SpendlySpacing.minTouchTarget),
    );
  });

  testWidgets('aceita ícone', (tester) async {
    await tester.pumpUi(
      SpendlyButton(label: 'Adicionar', icon: Icons.add, onPressed: () {}),
    );

    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.text('Adicionar'), findsOneWidget);
  });
}
