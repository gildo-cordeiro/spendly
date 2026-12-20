import 'package:material_ui/material_ui.dart';

import '../theme/spendly_palette.dart';
import '../theme/spendly_spacing.dart';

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
          color: context.palette.surface,
          borderRadius: BorderRadius.circular(SpendlySpacing.radiusSm),
          border: Border.all(color: context.palette.danger),
        ),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.palette.textPrimary),
        ),
      ),
    );
  }
}
