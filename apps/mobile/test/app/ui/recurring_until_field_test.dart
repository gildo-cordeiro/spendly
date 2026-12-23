import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/ui/ui.dart';
import 'package:spendly/core/date/reference_month.dart';

import 'pump_ui.dart';

void main() {
  const min = ReferenceMonth(2026, 12);

  testWidgets('vazio mostra "Sem data limite"', (tester) async {
    await tester.pumpUi(
      RecurringUntilField(value: null, min: min, onChanged: (_) {}),
    );

    expect(find.text('Sem data limite'), findsOneWidget);
    expect(find.byTooltip('Remover data limite'), findsNothing);
  });

  testWidgets('preenchido mostra o mês e permite limpar', (tester) async {
    ReferenceMonth? changed = const ReferenceMonth(2027, 12);
    await tester.pumpUi(
      RecurringUntilField(
        value: changed,
        min: min,
        onChanged: (month) => changed = month,
      ),
    );

    expect(find.text('dez. 2027'), findsOneWidget);

    await tester.tap(find.byTooltip('Remover data limite'));

    expect(changed, isNull);
  });

  testWidgets('escolhe o mês no diálogo e confirma', (tester) async {
    ReferenceMonth? changed;
    await tester.pumpUi(
      RecurringUntilField(value: null, min: min, onChanged: (m) => changed = m),
    );

    await tester.tap(find.text('Sem data limite'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Próximo mês'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(changed, const ReferenceMonth(2027, 1));
  });
}
