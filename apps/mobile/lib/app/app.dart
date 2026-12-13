import 'package:material_ui/material_ui.dart';

import '../core/date/reference_month.dart';
import 'home/home_shell.dart';
import 'theme/spendly_theme.dart';

class SpendlyApp extends StatelessWidget {
  const SpendlyApp({required this.initialMonth, super.key});

  final ReferenceMonth initialMonth;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spendly',
      debugShowCheckedModeBanner: false,
      theme: SpendlyTheme.light(),
      home: HomeShell(initialMonth: initialMonth),
    );
  }
}
