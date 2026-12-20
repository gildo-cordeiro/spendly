import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/app/ui/ui.dart';

import 'pump_ui.dart';

void main() {
  testWidgets('desenha o logo no tamanho pedido', (tester) async {
    await tester.pumpUi(const SpendlyLogo(size: 64));

    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(SpendlyLogo),
        matching: find.byType(CustomPaint),
      ),
    );

    expect(paint.size, const Size.square(64));
  });

  testWidgets('não aparece para leitores de tela', (tester) async {
    await tester.pumpUi(const SpendlyLogo());

    expect(
      find.descendant(
        of: find.byType(SpendlyLogo),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
  });
}
