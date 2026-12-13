import 'package:material_ui/material_ui.dart';

import '../theme/spendly_spacing.dart';

/// Card branco com borda suave e cantos arredondados, sem sombra.
class SpendlyCard extends StatelessWidget {
  const SpendlyCard({
    required this.child,
    this.title,
    this.onTap,
    this.padding = const EdgeInsets.all(SpendlySpacing.lg),
    super.key,
  });

  final Widget child;
  final String? title;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final content = Padding(
      padding: padding,
      child: title == null
          ? child
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: SpendlySpacing.md),
                child,
              ],
            ),
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}
