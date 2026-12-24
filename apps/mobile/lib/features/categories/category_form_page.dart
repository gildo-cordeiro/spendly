import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/submission_state.dart';
import '../expenses/category_picker.dart';
import '../expenses/expense_form_page.dart';
import '../expenses/expense_labels.dart';
import 'category_form_cubit.dart';

class CategoryFormPage extends StatelessWidget {
  const CategoryFormPage({required this.categories, this.category, super.key});

  /// Categorias do usuário, para oferecer o destino das despesas ao excluir.
  final List<Category> categories;
  final Category? category;

  /// Abre o formulário e devolve a mensagem de sucesso, ou nulo se nada mudou.
  static Future<String?> open(
    BuildContext context, {
    required List<Category> categories,
    Category? category,
  }) {
    return Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) =>
            CategoryFormPage(categories: categories, category: category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CategoryFormCubit(
        context.read<ExpenseRepository>(),
        categoryId: category?.id,
      ),
      child: CategoryFormView(categories: categories, category: category),
    );
  }
}

class CategoryFormView extends StatefulWidget {
  const CategoryFormView({required this.categories, this.category, super.key});

  final List<Category> categories;
  final Category? category;

  @override
  State<CategoryFormView> createState() => _CategoryFormViewState();
}

class _CategoryFormViewState extends State<CategoryFormView> {
  static const _maxName = 50;

  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.category?.name ?? '');
  late String _color =
      widget.category?.color ?? categoryColorOptions.keys.first;
  late String _icon = widget.category?.icon ?? 'category';
  late String _kind =
      widget.category?.kind.name ?? CategoryKindEnum.EXPENSE.name;
  late String? _budgetGroup = widget.category?.kind == CategoryKindEnum.INCOME
      ? null
      : widget.category?.budgetGroup.name;

  late int? _limitCents = widget.category?.monthlyLimitCents;

  bool get _isIncome => _kind == CategoryKindEnum.INCOME.name;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Na edição, ausente mantém o limite; 0 é o que o contrato pede para removê-lo.
  int? get clearedLimit =>
      widget.category?.monthlyLimitCents == null ? null : 0;

  void _save() {
    if (!_formKey.currentState!.validate() ||
        (!_isIncome && _budgetGroup == null)) {
      return;
    }
    context.read<CategoryFormCubit>().save(
      CategoryRequest(
        (b) => b
          ..name = _name.text.trim()
          ..color = _color
          ..icon = _icon
          ..kind = CategoryRequestKindEnum.valueOf(_kind)
          ..budgetGroup = _isIncome
              ? null
              : CategoryRequestBudgetGroupEnum.valueOf(_budgetGroup!)
          ..monthlyLimitCents = _isIncome ? null : _limitCents ?? clearedLimit,
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir categoria?'),
        content: Text(
          '"${widget.category!.name}" será excluída. Se ela tiver despesas, '
          'você escolhe o que fazer com elas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: dialogContext.palette.danger,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<CategoryFormCubit>().delete();
    }
  }

  Future<void> _resolveInUse() async {
    final cubit = context.read<CategoryFormCubit>();
    final current = widget.category!;
    final targets = [
      for (final category in widget.categories)
        if (!category.archived &&
            category.id != current.id &&
            category.kind == CategoryKindEnum.EXPENSE)
          category,
    ];
    final choice = await showModalBottomSheet<_InUseChoice>(
      context: context,
      showDragHandle: true,
      builder: (_) => _InUseSheet(
        category: current,
        canMove: current.kind == CategoryKindEnum.EXPENSE && targets.isNotEmpty,
      ),
    );
    cubit.dismissInUse();
    if (!mounted || choice == null) {
      return;
    }
    switch (choice) {
      case _InUseChoice.archive:
        await cubit.setArchived(archived: true);
      case _InUseChoice.move:
        final target = await showModalBottomSheet<String>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => CategoryPickerSheet(
            title: 'Mover despesas para',
            categories: targets,
            value: null,
          ),
        );
        if (target != null && mounted) {
          await cubit.delete(moveExpensesTo: target);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.category;
    return BlocConsumer<CategoryFormCubit, CategoryFormState>(
      listenWhen: (previous, current) =>
          previous.submission.status != current.submission.status ||
          previous.inUse != current.inUse,
      listener: (context, state) {
        if (state.submission.status == SubmissionStatus.succeeded) {
          Navigator.of(context).pop(state.submission.message);
        } else if (state.inUse) {
          unawaited(_resolveInUse());
        }
      },
      builder: (context, state) {
        final submission = state.submission;
        final enabled = !submission.submitting;
        final fieldErrors = submission.fieldErrors;
        const gap = SizedBox(height: SpendlySpacing.xl);
        return Scaffold(
          appBar: AppBar(
            title: Text(
              editing == null ? 'Nova categoria' : 'Editar categoria',
            ),
          ),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(SpendlySpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (submission.status == SubmissionStatus.failed &&
                        submission.message != null) ...[
                      FormAlert(submission.message!),
                      const SizedBox(height: SpendlySpacing.lg),
                    ],
                    if (editing?.archived ?? false) ...[
                      Text(
                        'Categoria arquivada: não aparece para novas despesas, '
                        'mas o histórico continua nela.',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: context.palette.textSecondary),
                      ),
                      const SizedBox(height: SpendlySpacing.lg),
                    ],
                    _Preview(name: _name, color: _color, icon: _icon),
                    const SizedBox(height: SpendlySpacing.lg),
                    SpendlyTextField(
                      label: 'Nome',
                      hint: 'Ex.: Mercado',
                      controller: _name,
                      enabled: enabled,
                      errorText: fieldErrors['name'],
                      onChanged: (_) => setState(() {}),
                      validator: (text) => (text?.trim() ?? '').isEmpty
                          ? 'Informe o nome.'
                          : null,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(_maxName),
                      ],
                    ),
                    if (editing == null) ...[
                      gap,
                      ChoiceField(
                        label: 'Tipo',
                        options: const [
                          ChoiceOption(
                            value: 'EXPENSE',
                            label: 'Despesa',
                            icon: Icons.north_east,
                          ),
                          ChoiceOption(
                            value: 'INCOME',
                            label: 'Receita',
                            icon: Icons.south_west,
                          ),
                        ],
                        value: _kind,
                        enabled: enabled,
                        onChanged: (kind) => setState(() => _kind = kind),
                      ),
                    ],
                    if (!_isIncome) ...[
                      gap,
                      ChoiceField(
                        label: 'Grupo 50/30/20',
                        options: [
                          for (final MapEntry(:key, :value)
                              in budgetGroupLabels.entries)
                            ChoiceOption(
                              value: key.name,
                              label: value,
                              icon: budgetGroupIcons[key.name],
                            ),
                        ],
                        value: _budgetGroup,
                        requiredMessage: 'Escolha o grupo.',
                        errorText: fieldErrors['budgetGroup'],
                        enabled: enabled,
                        onChanged: (group) =>
                            setState(() => _budgetGroup = group),
                      ),
                      gap,
                      MoneyField(
                        label: 'Limite mensal (opcional)',
                        initialCents: _limitCents,
                        errorText: fieldErrors['monthlyLimitCents'],
                        enabled: enabled,
                        onChanged: (cents) => _limitCents = cents == 0
                            ? null
                            : cents,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: SpendlySpacing.xs),
                        child: Text(
                          'Avisamos quando o gasto chegar a 80% e ao estourar.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: context.palette.textSecondary),
                        ),
                      ),
                    ],
                    gap,
                    ColorField(
                      value: _color,
                      errorText: fieldErrors['color'],
                      onChanged: enabled
                          ? (color) => setState(() => _color = color)
                          : null,
                    ),
                    gap,
                    _IconField(
                      value: _icon,
                      color: _color,
                      errorText: fieldErrors['icon'],
                      onChanged: enabled
                          ? (icon) => setState(() => _icon = icon)
                          : null,
                    ),
                    gap,
                    SpendlyButton(
                      label: 'Salvar categoria',
                      icon: Icons.check,
                      onPressed: _save,
                      loading: submission.submitting,
                      expand: true,
                    ),
                    if (editing != null) ...[
                      const SizedBox(height: SpendlySpacing.md),
                      SpendlyButton.secondary(
                        label: editing.archived
                            ? 'Reativar categoria'
                            : 'Arquivar categoria',
                        icon: editing.archived
                            ? Icons.unarchive_outlined
                            : Icons.archive_outlined,
                        expand: true,
                        onPressed: enabled
                            ? () => context
                                  .read<CategoryFormCubit>()
                                  .setArchived(archived: !editing.archived)
                            : null,
                      ),
                      const SizedBox(height: SpendlySpacing.sm),
                      TextButton.icon(
                        onPressed: enabled ? _confirmDelete : null,
                        style: TextButton.styleFrom(
                          foregroundColor: context.palette.danger,
                          minimumSize: const Size.fromHeight(
                            SpendlySpacing.minTouchTarget,
                          ),
                        ),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Excluir categoria'),
                      ),
                    ],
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

class _Preview extends StatelessWidget {
  const _Preview({required this.name, required this.color, required this.icon});

  final TextEditingController name;
  final String color;
  final String icon;

  @override
  Widget build(BuildContext context) {
    final text = name.text.trim();
    return ExcludeSemantics(
      child: Row(
        children: [
          CategoryBadge(color: color, icon: icon, size: 56),
          const SizedBox(width: SpendlySpacing.lg),
          Expanded(
            child: Text(
              text.isEmpty ? 'Nova categoria' : text,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: text.isEmpty
                    ? context.palette.textSecondary
                    : context.palette.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SwatchSection extends StatelessWidget {
  const _SwatchSection({
    required this.label,
    required this.children,
    this.errorText,
  });

  final String label;
  final List<Widget> children;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final error = errorText;
    return Semantics(
      label: label,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label),
          const SizedBox(height: SpendlySpacing.sm),
          Wrap(
            spacing: SpendlySpacing.sm,
            runSpacing: SpendlySpacing.sm,
            children: children,
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: SpendlySpacing.xs),
              child: Text(
                error,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.palette.danger),
              ),
            ),
        ],
      ),
    );
  }
}

class ColorField extends StatelessWidget {
  const ColorField({
    required this.value,
    required this.onChanged,
    this.errorText,
    super.key,
  });

  final String value;
  final ValueChanged<String>? onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final options = {
      ...categoryColorOptions,
      if (!categoryColorOptions.containsKey(value)) value: 'Cor atual',
    };
    return _SwatchSection(
      label: 'Cor',
      errorText: errorText,
      children: [
        for (final MapEntry(key: hex, value: name) in options.entries)
          _Swatch.color(
            label: name,
            selected: hex == value,
            onTap: onChanged == null ? null : () => onChanged!(hex),
            color: categoryColor(context, hex),
          ),
      ],
    );
  }
}

class _IconField extends StatelessWidget {
  const _IconField({
    required this.value,
    required this.color,
    required this.onChanged,
    this.errorText,
  });

  final String value;
  final String color;
  final ValueChanged<String>? onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final tint = categoryColor(context, color);
    final names = [
      ...categoryIconNames,
      if (!categoryIconNames.contains(value)) value,
    ];
    return _SwatchSection(
      label: 'Ícone',
      errorText: errorText,
      children: [
        for (final name in names)
          _Swatch.icon(
            label: categoryIconLabel(name),
            selected: name == value,
            onTap: onChanged == null ? null : () => onChanged!(name),
            color: tint,
            icon: categoryIcon(name),
          ),
      ],
    );
  }
}

/// Opção redonda de escolha única. A de cor é preenchida e, selecionada, ganha um anel escuro
/// afastado do círculo; a de ícone ganha fundo e borda na cor da categoria.
class _Swatch extends StatelessWidget {
  const _Swatch.color({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.color,
  }) : icon = null;

  const _Swatch.icon({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.color,
    required IconData this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    const size = SpendlySpacing.minTouchTarget;
    final icon = this.icon;
    final BoxDecoration decoration;
    final Widget content;
    if (icon == null) {
      decoration = BoxDecoration(
        shape: BoxShape.circle,
        color: context.palette.surface,
        border: Border.all(
          color: selected
              ? context.palette.textPrimary
              : context.palette.surface,
          width: 2,
        ),
      );
      content = AnimatedContainer(
        duration: SpendlyMotion.short,
        curve: SpendlyMotion.curve,
        margin: EdgeInsets.all(selected ? 4 : 2),
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
    } else {
      decoration = BoxDecoration(
        shape: BoxShape.circle,
        color: selected
            ? color.withValues(alpha: 0.14)
            : context.palette.surface,
        border: Border.all(
          color: selected ? color : context.palette.border,
          width: selected ? 2 : 1,
        ),
      );
      content = Center(child: Icon(icon, color: color, size: 22));
    }
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: AnimatedContainer(
          duration: SpendlyMotion.short,
          curve: SpendlyMotion.curve,
          width: size,
          height: size,
          decoration: decoration,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

enum _InUseChoice { archive, move }

class _InUseSheet extends StatelessWidget {
  const _InUseSheet({required this.category, required this.canMove});

  final Category category;
  final bool canMove;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
            Semantics(
              header: true,
              child: Text(
                category.kind == CategoryKindEnum.INCOME
                    ? '"${category.name}" tem receitas'
                    : '"${category.name}" tem despesas',
                style: textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: SpendlySpacing.sm),
            Text(
              canMove
                  ? 'Arquive para manter o histórico nela, ou mova as despesas '
                        'para outra categoria e exclua esta.'
                  : 'Arquive para manter o histórico nela.',
              style: textTheme.bodyMedium?.copyWith(
                color: context.palette.textSecondary,
              ),
            ),
            const SizedBox(height: SpendlySpacing.xl),
            SpendlyButton(
              label: 'Arquivar categoria',
              icon: Icons.archive_outlined,
              expand: true,
              onPressed: () => Navigator.of(context).pop(_InUseChoice.archive),
            ),
            if (canMove) ...[
              const SizedBox(height: SpendlySpacing.md),
              SpendlyButton.secondary(
                label: 'Mover despesas e excluir',
                icon: Icons.drive_file_move_outline,
                expand: true,
                onPressed: () => Navigator.of(context).pop(_InUseChoice.move),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
