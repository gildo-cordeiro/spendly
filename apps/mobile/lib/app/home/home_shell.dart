import 'package:material_ui/material_ui.dart';

import 'package:spendly_api/spendly_api.dart';

import '../../core/date/reference_month.dart';
import '../../features/auth/account_button.dart';
import '../../features/auth/email_verification_banner.dart';
import '../../features/categories/categories_page.dart';
import '../../features/monthly_sheet/monthly_sheet_page.dart';
import '../../features/reminders/reminders_page.dart';
import '../../features/summary/summary_page.dart';
import '../../features/tasks/tasks_page.dart';
import '../ui/ui.dart';

enum HomeDestination {
  tasks(
    'Tarefas',
    'Lista de tarefas',
    Icons.checklist_outlined,
    Icons.checklist,
    usesMonth: false,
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

  const HomeDestination(
    this.label,
    this.title,
    this.icon,
    this.selectedIcon, {
    this.usesMonth = true,
  });

  final String label;
  final String title;
  final IconData icon;
  final IconData selectedIcon;
  final bool usesMonth;
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    required this.initialMonth,
    required this.user,
    required this.onSignOut,
    super.key,
  });

  final ReferenceMonth initialMonth;
  final User user;
  final VoidCallback onSignOut;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  var _destination = HomeDestination.summary;
  late var _month = widget.initialMonth;

  String get _firstName => widget.user.name.trim().split(RegExp(r'\s+')).first;

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return Scaffold(
      appBar: AppBar(
        leading: AccountButton(
          user: user,
          onSignOut: widget.onSignOut,
          onOpenCategories: () => CategoriesPage.open(context, month: _month),
          onOpenReminders: () => RemindersPage.open(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_destination.label),
            if (_firstName.isNotEmpty)
              Text(
                'Olá, $_firstName',
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.palette.textSecondary),
              ),
          ],
        ),
        actions: [
          if (_destination.usesMonth)
            MonthPicker(
              value: _month,
              compact: true,
              onChanged: (month) => setState(() => _month = month),
            ),
          const SizedBox(width: SpendlySpacing.xs),
        ],
      ),
      body: Column(
        children: [
          if (!user.emailVerified) EmailVerificationBanner(email: user.email),
          Expanded(
            child: _FadeIndexedStack(
              index: _destination.index,
              children: [
                const TasksPage(),
                SummaryPage(month: _month),
                MonthlySheetPage(month: _month),
              ],
            ),
          ),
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

/// [IndexedStack] que mantém o estado das abas e faz a aba nova surgir com
/// um leve fade e deslize.
class _FadeIndexedStack extends StatefulWidget {
  const _FadeIndexedStack({required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  State<_FadeIndexedStack> createState() => _FadeIndexedStackState();
}

class _FadeIndexedStackState extends State<_FadeIndexedStack>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: SpendlyMotion.medium,
    value: 1,
  );
  late final _curved = CurvedAnimation(
    parent: _controller,
    curve: SpendlyMotion.curve,
  );
  late final _offset = Tween(
    begin: const Offset(0, 0.015),
    end: Offset.zero,
  ).animate(_curved);

  @override
  void didUpdateWidget(_FadeIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index &&
        !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curved,
      child: SlideTransition(
        position: _offset,
        child: IndexedStack(index: widget.index, children: widget.children),
      ),
    );
  }
}
