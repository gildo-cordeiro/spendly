import 'package:material_ui/material_ui.dart';

/// Chip de categoria, selecionável em filtros e no formulário de despesa.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    required this.label,
    this.selected = false,
    this.onSelected,
    this.icon,
    super.key,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      avatar: icon == null ? null : Icon(icon, size: 18),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
