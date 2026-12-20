import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/theme/spendly_colors.dart';
import '../../core/date/reference_month.dart';

const paymentMethodLabels = {
  'CREDIT': 'Crédito',
  'DEBIT': 'Débito',
  'PIX': 'Pix',
  'CASH': 'Dinheiro',
  'OTHER': 'Outros',
};

const scopeLabels = {'PERSONAL': 'Pessoal', 'SHARED': 'Compartilhada'};

const _categoryIcons = <String, IconData>{
  'home': Icons.home_outlined,
  'shopping_cart': Icons.shopping_cart_outlined,
  'directions_car': Icons.directions_car_outlined,
  'medical_services': Icons.medical_services_outlined,
  'school': Icons.school_outlined,
  'sports_esports': Icons.sports_esports_outlined,
  'restaurant': Icons.restaurant,
  'shopping_bag': Icons.shopping_bag_outlined,
  'subscriptions': Icons.subscriptions_outlined,
  'flight': Icons.flight,
  'savings': Icons.savings_outlined,
  'trending_up': Icons.trending_up,
  'pets': Icons.pets,
  'fitness_center': Icons.fitness_center,
  'receipt_long': Icons.receipt_long_outlined,
  'card_giftcard': Icons.card_giftcard,
};

IconData categoryIcon(String name) =>
    _categoryIcons[name] ?? Icons.category_outlined;

IconData scopeIcon(String scope) =>
    scope == 'SHARED' ? Icons.group_outlined : Icons.person_outline;

Date defaultExpenseDate(ReferenceMonth month, DateTime today) =>
    ReferenceMonth.fromDate(today) == month
    ? Date(today.year, today.month, today.day)
    : Date(month.year, month.month, 1);

final budgetGroupLabels = {
  CategoryBudgetGroupEnum.NEEDS: 'Necessidades',
  CategoryBudgetGroupEnum.WANTS: 'Desejos',
  CategoryBudgetGroupEnum.SAVINGS: 'Poupança e investimentos',
  CategoryBudgetGroupEnum.UNCLASSIFIED: 'Sem classificação',
};

Color categoryColor(String hex) {
  final value = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  if (hex.length != 7 || value == null) {
    return SpendlyColors.primary;
  }
  return Color(0xFF000000 | value);
}
