import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/notification_import/notification_import_service.dart';
import '../../core/notification_import/purchase_draft.dart';
import '../incomes/income_form_page.dart';
import 'draft_tile.dart';

class PendingIncomeDrafts extends StatefulWidget {
  const PendingIncomeDrafts({
    required this.service,
    required this.day,
    super.key,
  });

  final NotificationImportService service;
  final Date day;

  @override
  State<PendingIncomeDrafts> createState() => _PendingIncomeDraftsState();
}

class _PendingIncomeDraftsState extends State<PendingIncomeDrafts> {
  List<PurchaseDraft> _drafts = const [];
  StreamSubscription<void>? _updates;

  @override
  void initState() {
    super.initState();
    _updates = widget.service.updates.listen((_) => unawaited(_load()));
    unawaited(_load());
  }

  @override
  void dispose() {
    unawaited(_updates?.cancel());
    super.dispose();
  }

  Future<void> _load() async {
    final pending = await widget.service.pending();
    if (mounted) {
      setState(() => _drafts = pending);
    }
  }

  Future<void> _register(PurchaseDraft draft) async {
    final saved = await IncomeFormPage.open(
      context,
      initialDate: draft.date.toDate(),
      draft: draft,
    );
    if (saved == true) {
      await widget.service.dismiss(draft.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final drafts = [
      for (final draft in _drafts)
        if (draft.isIncome && draft.date.toDate() == widget.day) draft,
    ];
    if (drafts.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SpendlySpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Para revisar',
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(color: context.palette.textSecondary),
          ),
          for (final draft in drafts)
            DraftTile(
              key: ValueKey(draft.id),
              draft: draft,
              onTap: () => _register(draft),
              onDismiss: () => widget.service.dismiss(draft.id),
            ),
        ],
      ),
    );
  }
}
