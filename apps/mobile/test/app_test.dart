import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/app/app.dart';

void main() {
  testWidgets('mostra o nome do produto', (tester) async {
    await tester.pumpWidget(const SpendlyApp());
    expect(find.text('Spendly'), findsOneWidget);
  });
}
