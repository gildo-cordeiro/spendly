import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/theme/theme_mode_cubit.dart';
import '../../app/ui/ui.dart';

class AccountButton extends StatelessWidget {
  const AccountButton({
    required this.user,
    required this.onSignOut,
    required this.onOpenCategories,
    required this.onOpenCards,
    required this.onOpenGoals,
    required this.onOpenMascot,
    required this.onOpenReminders,
    required this.onOpenSharedAccount,
    this.onOpenNotificationImport,
    super.key,
  });

  final User user;
  final VoidCallback onSignOut;
  final VoidCallback onOpenCategories;
  final VoidCallback onOpenCards;
  final VoidCallback onOpenGoals;
  final VoidCallback onOpenMascot;
  final VoidCallback onOpenReminders;
  final VoidCallback onOpenSharedAccount;
  final VoidCallback? onOpenNotificationImport;

  String get _initial {
    final name = user.name.trim();
    return name.isEmpty ? '?' : name.characters.first.toUpperCase();
  }

  void _openAccount(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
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
                Text(user.name, style: textTheme.titleMedium),
                const SizedBox(height: SpendlySpacing.xs),
                Text(
                  user.email,
                  style: textTheme.bodyMedium?.copyWith(
                    color: sheetContext.palette.textSecondary,
                  ),
                ),
                const SizedBox(height: SpendlySpacing.lg),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.category_outlined),
                  title: const Text('Categorias'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onOpenCategories();
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.credit_card_outlined),
                  title: const Text('Cartões'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onOpenCards();
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.savings_outlined),
                  title: const Text('Metas'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onOpenGoals();
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.pets_outlined),
                  title: const Text('Meu mascote'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onOpenMascot();
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Lembretes'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onOpenReminders();
                  },
                ),
                if (onOpenNotificationImport != null)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.download_for_offline_outlined),
                    title: const Text('Importar do banco'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      onOpenNotificationImport!();
                    },
                  ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.favorite_border),
                  title: const Text('Conta compartilhada'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onOpenSharedAccount();
                  },
                ),
                const SizedBox(height: SpendlySpacing.md),
                const _AppearancePicker(),
                const SizedBox(height: SpendlySpacing.xl),
                SpendlyButton.secondary(
                  label: 'Sair',
                  icon: Icons.logout,
                  expand: true,
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    onSignOut();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Conta de ${user.name}',
      onPressed: () => _openAccount(context),
      icon: ExcludeSemantics(
        child: CircleAvatar(
          radius: 16,
          backgroundColor: context.palette.accentSurface,
          foregroundColor: context.palette.onAccentSurface,
          child: Text(_initial),
        ),
      ),
    );
  }
}

class _AppearancePicker extends StatelessWidget {
  const _AppearancePicker();

  static const _options = [
    (ThemeMode.system, 'Automático', Icons.brightness_auto_outlined),
    (ThemeMode.light, 'Claro', Icons.light_mode_outlined),
    (ThemeMode.dark, 'Escuro', Icons.dark_mode_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final selected = context.watch<ThemeModeCubit>().state;
    return Semantics(
      container: true,
      label: 'Aparência',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Text(
              'Aparência',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          const SizedBox(height: SpendlySpacing.sm),
          Wrap(
            spacing: SpendlySpacing.sm,
            runSpacing: SpendlySpacing.sm,
            children: [
              for (final (mode, label, icon) in _options)
                ChoicePill(
                  label: label,
                  icon: icon,
                  selected: mode == selected,
                  onSelected: () => context.read<ThemeModeCubit>().select(mode),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
