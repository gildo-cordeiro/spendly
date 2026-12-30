import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import 'expense_labels.dart';

/// Campo de categoria: mostra a escolhida e abre uma folha com as categorias
/// agrupadas por 50/30/20.
class CategoryPickerField extends StatelessWidget {
  const CategoryPickerField({
    required this.categories,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.enabled = true,
    this.groupByBudget = true,
    this.flatGroupLabel = 'Categorias',
    super.key,
  });

  final List<Category> categories;
  final String? value;
  final ValueChanged<String> onChanged;
  final String? errorText;
  final bool enabled;
  final bool groupByBudget;
  final String flatGroupLabel;

  Future<void> _open(BuildContext context, FormFieldState<String> field) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CategoryPickerSheet(
        categories: categories,
        value: value,
        groupByBudget: groupByBudget,
        flatGroupLabel: flatGroupLabel,
      ),
    );
    if (picked != null) {
      onChanged(picked);
      field.didChange(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = categories.where((c) => c.id == value).firstOrNull;
    return FormField<String>(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (_) => value == null ? 'Escolha a categoria.' : null,
      builder: (field) {
        final open = enabled ? () => _open(context, field) : null;
        final error = field.errorText ?? errorText;
        return Semantics(
          button: true,
          enabled: enabled,
          label: [
            'Categoria, ${selected?.name ?? 'nenhuma escolhida'}',
            ?error,
          ].join('. '),
          onTap: open,
          excludeSemantics: true,
          child: InkWell(
            onTap: open,
            borderRadius: BorderRadius.circular(SpendlySpacing.radiusSm),
            child: InputDecorator(
              isEmpty: selected == null,
              decoration: InputDecoration(
                labelText: 'Categoria',
                errorText: error,
                enabled: enabled,
                suffixIcon: const Icon(Icons.expand_more),
              ),
              child: AnimatedSwitcher(
                duration: SpendlyMotion.short,
                child: selected == null
                    ? const SizedBox.shrink()
                    : Row(
                        key: ValueKey(selected.id),
                        children: [
                          CategoryAvatar(category: selected, size: 28),
                          const SizedBox(width: SpendlySpacing.md),
                          Expanded(
                            child: Text(
                              _displayName(selected),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

String _displayName(Category category) =>
    category.archived ? '${category.name} (arquivada)' : category.name;

class CategoryPickerSheet extends StatelessWidget {
  const CategoryPickerSheet({
    required this.categories,
    required this.value,
    this.title = 'Escolha a categoria',
    this.groupByBudget = true,
    this.flatGroupLabel = 'Categorias',
    super.key,
  });

  final List<Category> categories;
  final String? value;
  final String title;
  final bool groupByBudget;
  final String flatGroupLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    CategoryBudgetGroupEnum groupOf(Category category) =>
        budgetGroupLabels.containsKey(category.budgetGroup)
        ? category.budgetGroup
        : CategoryBudgetGroupEnum.UNCLASSIFIED;
    final groups = groupByBudget
        ? [
            for (final MapEntry(key: group, value: label)
                in budgetGroupLabels.entries)
              (
                label,
                [
                  for (final category in categories)
                    if (groupOf(category) == group) category,
                ],
              ),
          ].where((group) => group.$2.isNotEmpty)
        : [(flatGroupLabel, categories)];

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, controller) => CustomScrollView(
        controller: controller,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              SpendlySpacing.xl,
              0,
              SpendlySpacing.xl,
              SpendlySpacing.sm,
            ),
            sliver: SliverToBoxAdapter(
              child: Semantics(
                header: true,
                child: Text(title, style: textTheme.titleLarge),
              ),
            ),
          ),
          for (final (label, items) in groups) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                SpendlySpacing.xl,
                SpendlySpacing.lg,
                SpendlySpacing.xl,
                SpendlySpacing.sm,
              ),
              sliver: SliverToBoxAdapter(
                child: Semantics(
                  header: true,
                  child: Text(
                    label.toUpperCase(),
                    style: textTheme.labelMedium?.copyWith(
                      color: context.palette.textSecondary,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: SpendlySpacing.lg,
              ),
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 112,
                  mainAxisExtent:
                      64 + MediaQuery.textScalerOf(context).scale(40),
                  mainAxisSpacing: SpendlySpacing.sm,
                  crossAxisSpacing: SpendlySpacing.sm,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final category = items[index];
                  return CategoryTile(
                    category: category,
                    selected: category.id == value,
                    onTap: () => Navigator.of(context).pop(category.id),
                  );
                },
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: SpendlySpacing.xxl)),
        ],
      ),
    );
  }
}

class CategoryTile extends StatelessWidget {
  const CategoryTile({
    required this.category,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final Category category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(SpendlySpacing.radiusMd));
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: _displayName(category),
      onTap: onTap,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: SpendlyMotion.short,
        curve: SpendlyMotion.curve,
        decoration: BoxDecoration(
          color: selected
              ? context.palette.accentSurface
              : context.palette.surface,
          borderRadius: radius,
          border: Border.all(
            color: selected ? context.palette.primary : context.palette.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(SpendlySpacing.sm),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CategoryAvatar(category: category, size: 40),
                      const SizedBox(height: SpendlySpacing.sm),
                      Text(
                        _displayName(category),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: SpendlySpacing.xs + 2,
                  right: SpendlySpacing.xs + 2,
                  child: AnimatedScale(
                    scale: selected ? 1 : 0,
                    duration: SpendlyMotion.short,
                    curve: SpendlyMotion.curve,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: context.palette.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          Icons.check,
                          size: 14,
                          color: context.palette.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({required this.category, required this.size, super.key});

  final Category category;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CategoryBadge(color: category.color, icon: category.icon, size: size);
}

/// Ícone da categoria num círculo com a cor dela, a partir dos valores que a API guarda.
class CategoryBadge extends StatelessWidget {
  const CategoryBadge({
    required this.color,
    required this.icon,
    required this.size,
    super.key,
  });

  final String color;
  final String icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tint = categoryColor(context, color);
    return AnimatedContainer(
      duration: SpendlyMotion.short,
      curve: SpendlyMotion.curve,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      child: Icon(categoryIcon(icon), size: size * 0.55, color: tint),
    );
  }
}
