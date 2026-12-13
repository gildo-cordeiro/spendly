import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';

class TasksPage extends StatelessWidget {
  const TasksPage({required this.month, super.key});

  final ReferenceMonth month;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.checklist_outlined,
      message: 'O registro rápido de despesas de ${month.label} fica aqui.',
    );
  }
}
