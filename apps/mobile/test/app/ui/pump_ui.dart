import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';

extension PumpUi on WidgetTester {
  Future<void> pumpUi(Widget child) {
    return pumpWidget(
      MaterialApp(
        theme: SpendlyTheme.light(),
        home: Scaffold(
          body: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
  }
}
