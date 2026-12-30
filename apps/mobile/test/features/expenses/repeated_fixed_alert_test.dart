import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/notification_import/repeated_fixed_expense.dart';
import 'package:spendly/features/expenses/repeated_fixed_alert.dart';
import 'package:spendly_api/spendly_api.dart';

void main() {
  testWidgets('mostra a fixa e dispara as duas ações', (tester) async {
    var registered = 0;
    var anyway = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: SpendlyTheme.light(),
        home: Scaffold(
          body: RepeatedFixedAlert(
            fixed: RepeatedFixedExpense(
              description: 'Wellhub',
              amountCents: 5999,
              dueDate: Date(2026, 12, 29),
              cardName: 'Uniclass',
            ),
            onAlreadyRegistered: () => registered++,
            onRegisterAnyway: () => anyway++,
          ),
        ),
      ),
    );

    expect(find.text('Wellhub · Uniclass'), findsOneWidget);
    expect(find.textContaining('59,99'), findsOneWidget);

    await tester.tap(find.text('Já é essa, descartar aviso'));
    await tester.tap(find.text('Lançar mesmo assim'));

    expect(registered, 1);
    expect(anyway, 1);
  });
}
