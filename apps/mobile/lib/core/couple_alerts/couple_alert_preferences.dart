import 'package:equatable/equatable.dart';

class CoupleAlertPreferences extends Equatable {
  const CoupleAlertPreferences({
    this.enabled = true,
    this.expenses = true,
    this.incomes = true,
    this.invoices = true,
    this.showAmount = true,
    this.categoryLimits = true,
    this.reserveYield = true,
  });

  final bool enabled;
  final bool expenses;
  final bool incomes;
  final bool invoices;
  final bool showAmount;
  final bool categoryLimits;
  final bool reserveYield;

  CoupleAlertPreferences copyWith({
    bool? enabled,
    bool? expenses,
    bool? incomes,
    bool? invoices,
    bool? showAmount,
    bool? categoryLimits,
    bool? reserveYield,
  }) {
    return CoupleAlertPreferences(
      enabled: enabled ?? this.enabled,
      expenses: expenses ?? this.expenses,
      incomes: incomes ?? this.incomes,
      invoices: invoices ?? this.invoices,
      showAmount: showAmount ?? this.showAmount,
      categoryLimits: categoryLimits ?? this.categoryLimits,
      reserveYield: reserveYield ?? this.reserveYield,
    );
  }

  @override
  List<Object?> get props => [
    enabled,
    expenses,
    incomes,
    invoices,
    showAmount,
    categoryLimits,
    reserveYield,
  ];
}
