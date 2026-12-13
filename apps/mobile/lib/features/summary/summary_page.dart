import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';

class SummaryPage extends StatelessWidget {
  const SummaryPage({required this.month, super.key});

  final ReferenceMonth month;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.insights_outlined,
      message: 'O resumo financeiro de ${month.label} aparece aqui.',
    );
  }
}
