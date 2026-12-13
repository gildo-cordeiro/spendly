import 'package:material_ui/material_ui.dart';

import '../../core/date/reference_month.dart';
import '../../features/monthly_sheet/monthly_sheet_page.dart';
import '../../features/summary/summary_page.dart';
import '../../features/tasks/tasks_page.dart';
import '../ui/ui.dart';

enum HomeDestination {
  tasks(
    'Tarefas',
    'Lista de tarefas',
    Icons.checklist_outlined,
    Icons.checklist,
  ),
  summary(
    'Resumo',
    'Resumo financeiro',
    Icons.insights_outlined,
    Icons.insights,
  ),
  monthlySheet(
    'Planilha',
    'Planilha mensal',
    Icons.table_chart_outlined,
    Icons.table_chart,
  );

  const HomeDestination(this.label, this.title, this.icon, this.selectedIcon);

  final String label;
  final String title;
  final IconData icon;
  final IconData selectedIcon;
}

class HomeShell extends StatefulWidget {
  const HomeShell({required this.initialMonth, super.key});

  final ReferenceMonth initialMonth;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  var _destination = HomeDestination.summary;
  late var _month = widget.initialMonth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_destination.label),
        actions: [
          MonthPicker(
            value: _month,
            compact: true,
            onChanged: (month) => setState(() => _month = month),
          ),
          const SizedBox(width: SpendlySpacing.xs),
        ],
      ),
      body: IndexedStack(
        index: _destination.index,
        children: [
          TasksPage(month: _month),
          SummaryPage(month: _month),
          MonthlySheetPage(month: _month),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _destination.index,
        onDestinationSelected: (index) =>
            setState(() => _destination = HomeDestination.values[index]),
        destinations: [
          for (final destination in HomeDestination.values)
            NavigationDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: destination.label,
              tooltip: destination.title,
            ),
        ],
      ),
    );
  }
}
