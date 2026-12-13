import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/app/app.dart';
import 'package:spendly/core/date/reference_month.dart';

void main() {
  testWidgets('abre no resumo do mês inicial', (tester) async {
    await tester.pumpWidget(
      const SpendlyApp(initialMonth: ReferenceMonth(2026, 12)),
    );

    expect(find.text('dez. 2026'), findsOneWidget);
    expect(
      find.textContaining('resumo financeiro de Dezembro de 2026'),
      findsOneWidget,
    );
  });
}
