import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';

class MonthlySheetPage extends StatelessWidget {
  const MonthlySheetPage({required this.month, super.key});

  final ReferenceMonth month;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.table_chart_outlined,
      message: 'Todas as despesas de ${month.label} aparecem aqui.',
    );
  }
}
