import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';

class AppLockInvitation extends StatelessWidget {
  const AppLockInvitation({super.key});

  static Future<bool?> show(BuildContext context) => showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const AppLockInvitation(),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          SpendlySpacing.xl,
          0,
          SpendlySpacing.xl,
          SpendlySpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: CircleAvatar(
                radius: 32,
                backgroundColor: theme.colorScheme.primary.withValues(
                  alpha: .12,
                ),
                child: Icon(
                  Icons.fingerprint,
                  size: 36,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: SpendlySpacing.lg),
            Text(
              'Proteger o Spendly com a digital?',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: SpendlySpacing.sm),
            Text(
              'Peça a digital, o rosto ou o PIN do celular ao abrir o app. '
              'Suas finanças ficam só suas, mesmo com o celular desbloqueado.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: SpendlySpacing.xl),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Ativar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Agora não'),
            ),
            const SizedBox(height: SpendlySpacing.xs),
            Text(
              'Você pode mudar isso depois em Configurações.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
