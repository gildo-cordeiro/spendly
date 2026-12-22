import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import '../../core/notification_import/notification_import_service.dart';
import '../notification_import/notification_import_page.dart';

class NotificationsBell extends StatefulWidget {
  const NotificationsBell({required this.service, super.key});

  final NotificationImportService service;

  @override
  State<NotificationsBell> createState() => _NotificationsBellState();
}

class _NotificationsBellState extends State<NotificationsBell> {
  StreamSubscription<void>? _updates;
  var _toReview = 0;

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
    try {
      final count = (await widget.service.pending()).length;
      if (mounted) setState(() => _toReview = count);
    } on Object {
      return;
    }
  }

  Future<void> _open() async {
    await _load();
    if (!mounted) return;
    final openReview = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => _NotificationsSheet(toReview: _toReview),
    );
    if (openReview == true && mounted) {
      await NotificationImportPage.open(context, widget.service);
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: _toReview > 0
          ? 'Notificações, $_toReview para revisar'
          : 'Notificações',
      onPressed: _open,
      icon: Badge(
        isLabelVisible: _toReview > 0,
        label: Text('$_toReview'),
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}

class _NotificationsSheet extends StatelessWidget {
  const _NotificationsSheet({required this.toReview});

  final int toReview;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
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
            if (toReview == 0)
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
              )
            else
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
                onTap: () => Navigator.of(context).pop(true),
              ),
          ],
        ),
      ),
    );
  }
}
