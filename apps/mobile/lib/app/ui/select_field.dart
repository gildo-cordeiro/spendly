import 'package:material_ui/material_ui.dart';

import '../theme/spendly_motion.dart';
import '../theme/spendly_palette.dart';
import '../theme/spendly_spacing.dart';

class SelectOption<T> {
  const SelectOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Campo de escolha única que abre uma folha com as opções, no lugar do menu
/// suspenso do sistema.
class SpendlySelectField<T> extends StatelessWidget {
  const SpendlySelectField({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.sheetTitle,
    this.helperText,
    this.errorText,
    this.validator,
    this.enabled = true,
    super.key,
  });

  final String label;
  final List<SelectOption<T>> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final String? sheetTitle;
  final String? helperText;
  final String? errorText;
  final FormFieldValidator<T>? validator;
  final bool enabled;

  Future<void> _open(BuildContext context, FormFieldState<T> field) async {
    final picked = await showModalBottomSheet<SelectOption<T>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => _SelectSheet<T>(
        title: sheetTitle ?? label,
        options: options,
        value: value,
      ),
    );
    if (picked == null || !context.mounted) return;
    field.didChange(picked.value);
    onChanged?.call(picked.value);
  }

  @override
  Widget build(BuildContext context) {
    final selected = options.where((o) => o.value == value).firstOrNull;
    final interactive = enabled && onChanged != null;
    return FormField<T>(
      key: ValueKey(value),
      initialValue: value,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (field) {
        final open = interactive ? () => _open(context, field) : null;
        final error = field.errorText ?? errorText;
        return Semantics(
          button: true,
          enabled: interactive,
          label: [
            label,
            selected?.label ?? 'nenhuma opção escolhida',
            ?error,
          ].join(', '),
          onTap: open,
          excludeSemantics: true,
          child: InkWell(
            onTap: open,
            borderRadius: BorderRadius.circular(SpendlySpacing.radiusSm),
            child: InputDecorator(
              isEmpty: selected == null,
              decoration: InputDecoration(
                labelText: label,
                helperText: helperText,
                helperMaxLines: 3,
                errorText: error,
                enabled: interactive,
                suffixIcon: const Icon(Icons.expand_more),
              ),
              child: Text(
                selected?.label ?? '',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SelectSheet<T> extends StatelessWidget {
  const _SelectSheet({
    required this.title,
    required this.options,
    required this.value,
  });

  final String title;
  final List<SelectOption<T>> options;
  final T? value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: options.length > 6 ? 0.6 : 0.4,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      builder: (context, controller) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SpendlySpacing.xl,
              0,
              SpendlySpacing.xl,
              SpendlySpacing.md,
            ),
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          Expanded(
            child: ListView.builder(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(
                SpendlySpacing.md,
                0,
                SpendlySpacing.md,
                SpendlySpacing.xl,
              ),
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index];
                final selected = option.value == value;
                return Semantics(
                  button: true,
                  selected: selected,
                  inMutuallyExclusiveGroup: true,
                  label: option.label,
                  onTap: () => Navigator.of(context).pop(option),
                  excludeSemantics: true,
                  child: AnimatedContainer(
                    duration: SpendlyMotion.short,
                    curve: SpendlyMotion.curve,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    decoration: BoxDecoration(
                      color: selected ? palette.accentSurface : null,
                      borderRadius: BorderRadius.circular(
                        SpendlySpacing.radiusSm,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(
                        SpendlySpacing.radiusSm,
                      ),
                      onTap: () => Navigator.of(context).pop(option),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: SpendlySpacing.lg,
                          vertical: SpendlySpacing.md + 2,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                option.label,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(
                                      color: selected
                                          ? palette.onAccentSurface
                                          : palette.textPrimary,
                                      fontWeight: selected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                    ),
                              ),
                            ),
                            if (selected)
                              Icon(
                                Icons.check,
                                size: 20,
                                color: palette.onAccentSurface,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
