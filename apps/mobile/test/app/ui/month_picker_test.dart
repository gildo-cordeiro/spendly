import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/app/ui/ui.dart';
import 'package:spendly/core/date/reference_month.dart';

import 'pump_ui.dart';

void main() {
  testWidgets('com letra grande numa tela estreita não estoura', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(640, 1280);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpUi(
      MonthPicker(value: const ReferenceMonth(2026, 12), onChanged: (_) {}),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Dezembro de 2026'), findsOneWidget);
  });

  testWidgets('mostra o mês e navega pelas setas', (tester) async {
    ReferenceMonth? selected;
    await tester.pumpUi(
      MonthPicker(
        value: const ReferenceMonth(2026, 12),
        onChanged: (value) => selected = value,
      ),
    );

    expect(find.text('Dezembro de 2026'), findsOneWidget);

    await tester.tap(find.byTooltip('Próximo mês'));
    expect(selected, const ReferenceMonth(2027, 1));

    await tester.tap(find.byTooltip('Mês anterior'));
    expect(selected, const ReferenceMonth(2026, 11));
  });

  testWidgets('desabilita as setas nos limites', (tester) async {
    ReferenceMonth? selected;
    const month = ReferenceMonth(2026, 12);
    await tester.pumpUi(
      MonthPicker(
        value: month,
        min: month,
        max: month,
        onChanged: (value) => selected = value,
      ),
    );

    await tester.tap(find.byTooltip('Próximo mês'));
    await tester.tap(find.byTooltip('Mês anterior'));

    expect(selected, isNull);
  });

  testWidgets('no modo compacto mostra o mês abreviado', (tester) async {
    await tester.pumpUi(
      MonthPicker(
        value: const ReferenceMonth(2026, 12),
        compact: true,
        onChanged: (_) {},
      ),
    );

    expect(find.text('dez. 2026'), findsOneWidget);
    expect(find.bySemanticsLabel('Dezembro de 2026'), findsOneWidget);
  });

  testWidgets('expandido põe as setas nas pontas e o mês no centro', (
    tester,
  ) async {
    await tester.pumpUi(
      SizedBox(
        width: 300,
        child: MonthPicker(
          value: const ReferenceMonth(2026, 12),
          compact: true,
          expand: true,
          onChanged: (_) {},
        ),
      ),
    );

    final previous = tester.getCenter(find.byTooltip('Mês anterior'));
    final next = tester.getCenter(find.byTooltip('Próximo mês'));
    final label = tester.getCenter(find.text('dez. 2026'));
    expect(next.dx - previous.dx, greaterThan(240));
    expect(label.dx, closeTo((previous.dx + next.dx) / 2, 1));
  });
}
