import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';

/// Avatar com a inicial do usuário; abre a conta com nome, e-mail e "Sair".
class AccountButton extends StatelessWidget {
  const AccountButton({required this.user, required this.onSignOut, super.key});

  final User user;
  final VoidCallback onSignOut;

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
          child: Padding(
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
                    color: SpendlyColors.textSecondary,
                  ),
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
          backgroundColor: SpendlyColors.secondaryLight,
          foregroundColor: SpendlyColors.primaryDark,
          child: Text(_initial),
        ),
      ),
    );
  }
}
