import 'package:material_ui/material_ui.dart';

import '../theme/spendly_colors.dart';
import '../theme/spendly_spacing.dart';

/// Mensagem de erro do formulário, anunciada pelo leitor de tela quando aparece.
class FormAlert extends StatelessWidget {
  const FormAlert(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(SpendlySpacing.md),
        decoration: BoxDecoration(
          color: SpendlyColors.surface,
          borderRadius: BorderRadius.circular(SpendlySpacing.radiusSm),
          border: Border.all(color: SpendlyColors.danger),
        ),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: SpendlyColors.textPrimary),
        ),
      ),
    );
  }
}
