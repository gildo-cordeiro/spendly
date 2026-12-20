import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/app/ui/ui.dart';

import 'pump_ui.dart';

void main() {
  testWidgets('desenha o logo no tamanho pedido', (tester) async {
    await tester.pumpUi(const SpendlyLogo(size: 64));

    final image = tester.widget<Image>(
      find.descendant(
        of: find.byType(SpendlyLogo),
        matching: find.byType(Image),
      ),
    );

    expect(image.width, 64);
    expect(image.height, 64);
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
