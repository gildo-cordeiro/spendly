import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';

class AccountButton extends StatelessWidget {
  const AccountButton({
    required this.user,
    required this.onSignOut,
    required this.onOpenCategories,
    required this.onOpenCards,
    required this.onOpenInstallments,
    required this.onOpenGoals,
    required this.onOpenSettings,
    required this.onOpenAccount,
    super.key,
  });

  final User user;
  final VoidCallback onSignOut;
  final VoidCallback onOpenCategories;
  final VoidCallback onOpenCards;
  final VoidCallback onOpenInstallments;
  final VoidCallback onOpenGoals;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenAccount;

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
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(user.name, style: textTheme.titleMedium),
                  subtitle: Text(
                    user.email,
                    style: textTheme.bodyMedium?.copyWith(
                      color: sheetContext.palette.textSecondary,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onOpenAccount();
                  },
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
                  leading: const Icon(Icons.calendar_month_outlined),
                  title: const Text('Parcelas por mês'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onOpenInstallments();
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
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('Configurações'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onOpenSettings();
                  },
                ),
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
