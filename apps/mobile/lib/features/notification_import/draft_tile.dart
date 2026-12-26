import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import '../../core/notification_import/purchase_draft.dart';

class DraftTile extends StatelessWidget {
  const DraftTile({
    required this.draft,
    required this.onTap,
    required this.onDismiss,
    super.key,
  });

  final PurchaseDraft draft;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final success = context.palette.success;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: draft.isIncome ? Icon(Icons.add, color: success) : null,
      title: Text(draft.description),
      subtitle: Text(
        '${draft.bank.label} · ${formatDate(draft.date.toDate())}'
        '${draft.isIncome ? ' · Receita' : ''}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            draft.isIncome
                ? '+ ${formatBrl(draft.amountCents)}'
                : formatBrl(draft.amountCents),
            style: draft.isIncome ? TextStyle(color: success) : null,
          ),
          IconButton(
            tooltip: 'Descartar',
            icon: const Icon(Icons.close),
            onPressed: onDismiss,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
