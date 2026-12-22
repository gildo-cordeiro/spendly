import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/api/api_failure.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/money_format.dart';
import '../../core/notification_import/notification_import_service.dart';
import '../expenses/expense_actions.dart';
import '../notification_import/notification_import_page.dart';

class NotificationsBell extends StatefulWidget {
  const NotificationsBell({this.service, this.now = DateTime.now, super.key});

  final NotificationImportService? service;
  final DateTime Function() now;

  @override
  State<NotificationsBell> createState() => _NotificationsBellState();
}

class _NotificationsBellState extends State<NotificationsBell>
    with ExpenseActions {
  StreamSubscription<void>? _importUpdates;
  StreamSubscription<void>? _expenseChanges;
  var _request = 0;
  var _toReview = 0;
  var _dueToday = <MonthlyExpense>[];

  int get _count => _toReview + _dueToday.length;

  @override
  ReferenceMonth get actionsMonth => ReferenceMonth.fromDate(widget.now());

  @override
  DateTime actionsNow() => widget.now();

  @override
  void initState() {
    super.initState();
    _importUpdates = widget.service?.updates.listen((_) => unawaited(_load()));
    _expenseChanges = context.read<ExpenseRepository>().changes.listen(
      (_) => unawaited(_load()),
    );
    unawaited(_load());
  }

  @override
  void dispose() {
    unawaited(_importUpdates?.cancel());
    unawaited(_expenseChanges?.cancel());
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_request;
    final repository = context.read<ExpenseRepository>();
    final today = widget.now().toDate();
    var toReview = _toReview;
    var due = _dueToday;
    try {
      toReview = (await widget.service?.pending())?.length ?? 0;
    } on Object {
      toReview = _toReview;
    }
    try {
      due = [
        for (final item in await repository.listDay(today))
          if (item.installment.dueDate == today && !item.installment.paid) item,
      ];
    } on ApiFailure {
      due = _dueToday;
    }
    if (mounted && request == _request) {
      setState(() {
        _toReview = toReview;
        _dueToday = due;
      });
    }
  }

  Future<void> _open() async {
    await _load();
    if (!mounted) return;
    final choice = await showModalBottomSheet<_Choice>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) =>
          _NotificationsSheet(toReview: _toReview, dueToday: _dueToday),
    );
    if (!mounted) return;
    switch (choice) {
      case _OpenReview():
        final service = widget.service;
        if (service != null) {
          await NotificationImportPage.open(context, service);
        }
      case _OpenExpense(:final expense):
        openExpenseDetails(expense);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: _count > 0 ? 'Notificações, $_count novas' : 'Notificações',
      onPressed: _open,
      icon: Badge(
        isLabelVisible: _count > 0,
        label: Text('$_count'),
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}

sealed class _Choice {
  const _Choice();
}

class _OpenReview extends _Choice {
  const _OpenReview();
}

class _OpenExpense extends _Choice {
  const _OpenExpense(this.expense);

  final Expense expense;
}

class _NotificationsSheet extends StatelessWidget {
  const _NotificationsSheet({required this.toReview, required this.dueToday});

  final int toReview;
  final List<MonthlyExpense> dueToday;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final empty = toReview == 0 && dueToday.isEmpty;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          SpendlySpacing.xl,
          0,
          SpendlySpacing.xl,
          SpendlySpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Notificações', style: textTheme.titleMedium),
            const SizedBox(height: SpendlySpacing.sm),
            if (empty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: SpendlySpacing.lg,
                ),
                child: Text(
                  'Nada novo por aqui.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: context.palette.textSecondary,
                  ),
                ),
              ),
            if (toReview > 0)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.fact_check_outlined),
                title: const Text('Para revisar'),
                subtitle: Text(
                  toReview == 1
                      ? '1 compra lida das notificações do banco'
                      : '$toReview compras lidas das notificações do banco',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).pop(const _OpenReview()),
              ),
            for (final item in dueToday)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_outlined),
                title: Text('Vence hoje: ${item.expense.description}'),
                subtitle: Text(formatBrl(item.installment.amountCents)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    Navigator.of(context).pop(_OpenExpense(item.expense)),
              ),
          ],
        ),
      ),
    );
  }
}
