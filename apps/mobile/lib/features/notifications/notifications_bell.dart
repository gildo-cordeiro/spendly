import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/notification_import/notification_import_service.dart';
import '../expenses/expense_actions.dart';
import '../notification_import/notification_import_page.dart';
import 'notifications_page.dart';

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
  final _version = ValueNotifier(0);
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
    _version.dispose();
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
      _version.value++;
    }
  }

  Future<void> _open() async {
    await _load();
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ListenableBuilder(
          listenable: _version,
          builder: (_, _) => NotificationsPage(
            toReview: _toReview,
            dueToday: _dueToday,
            onOpenReview: _openReview,
            onOpenExpense: openExpenseDetails,
          ),
        ),
      ),
    );
  }

  Future<void> _openReview() async {
    final service = widget.service;
    if (service != null) {
      await NotificationImportPage.open(context, service);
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
