import 'package:material_ui/material_ui.dart';

import '../theme/spendly_palette.dart';
import '../theme/spendly_motion.dart';
import '../theme/spendly_spacing.dart';

/// Opção de escolha única em formato de pílula. Selecionada, fica preenchida com a
/// cor primária; a troca é animada.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.expand = false,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onSelected;
  final IconData? icon;

  /// Centraliza o conteúdo; use quando a pílula estiver num `Expanded`.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onSelected != null;
    final foreground = selected
        ? context.palette.onPrimary
        : enabled
        ? context.palette.textPrimary
        : context.palette.textSecondary;
    final icon = this.icon;
    const shape = StadiumBorder();
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      enabled: enabled,
      label: label,
      onTap: onSelected,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: SpendlyMotion.short,
        curve: SpendlyMotion.curve,
        constraints: const BoxConstraints(
          minHeight: SpendlySpacing.minTouchTarget,
        ),
        decoration: ShapeDecoration(
          shape: StadiumBorder(
            side: BorderSide(
              color: selected
                  ? context.palette.primary
                  : context.palette.border,
            ),
          ),
          color: selected ? context.palette.primary : context.palette.surface,
          shadows: [
            BoxShadow(
              color: context.palette.primary.withValues(
                alpha: selected ? 0.28 : 0,
              ),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: shape,
            onTap: onSelected,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SpendlySpacing.lg,
                vertical: SpendlySpacing.md,
              ),
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: foreground),
                duration: SpendlyMotion.short,
                curve: SpendlyMotion.curve,
                builder: (context, color, _) => Row(
                  mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 18, color: color),
                      const SizedBox(width: SpendlySpacing.sm),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: color,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
