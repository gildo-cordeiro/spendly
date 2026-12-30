import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/notification_import/bank.dart';
import 'package:spendly/core/notification_import/purchase_draft.dart';
import 'package:spendly/core/notification_import/repeated_fixed_expense.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../support/fake_api.dart';

MonthlyExpense fixed({
  String description = 'Wellhub',
  int amountCents = 5999,
  String dueDate = '2026-12-29',
  bool recurring = true,
}) {
  final expense = expenseJson(
    description: description,
    amountCents: amountCents,
    date: dueDate,
    card: cardJson(name: 'Uniclass'),
  )..['recurring'] = recurring;
  return standardSerializers.deserializeWith(
    MonthlyExpense.serializer,
    monthlyExpenseJson(expense),
  )!;
}

PurchaseDraft draft({
  String description = 'Wellhub CORDEIRO',
  int amountCents = 5999,
  DateTime? date,
  bool isIncome = false,
}) => PurchaseDraft(
  id: 'd1',
  bank: Bank.itau,
  description: description,
  amountCents: amountCents,
  date: date ?? DateTime(2026, 12, 29, 12, 4),
  isIncome: isIncome,
);

void main() {
  test('acha a fixa com nome parecido, mesmo valor e data próxima', () {
    final match = findRepeatedFixedExpense(draft(), [fixed()]);

    expect(match?.description, 'Wellhub');
    expect(match?.cardName, 'Uniclass');
    expect(match?.amountCents, 5999);
  });

  test('aceita o nome da compra mais curto que o da fixa', () {
    final match = findRepeatedFixedExpense(draft(description: 'Wellhub'), [
      fixed(description: 'Wellhub Cordeiro'),
    ]);

    expect(match, isNotNull);
  });

  test('ignora acentos e maiúsculas', () {
    final match = findRepeatedFixedExpense(
      draft(description: 'ACADEMIA SÃO JOÃO'),
      [fixed(description: 'Academia Sao Joao')],
    );

    expect(match, isNotNull);
  });

  test('não avisa com valor diferente', () {
    expect(
      findRepeatedFixedExpense(draft(amountCents: 6000), [fixed()]),
      isNull,
    );
  });

  test('não avisa com nome diferente', () {
    expect(
      findRepeatedFixedExpense(draft(description: 'Mercado Central'), [
        fixed(),
      ]),
      isNull,
    );
  });

  test('não avisa com data distante da ocorrência', () {
    expect(
      findRepeatedFixedExpense(draft(date: DateTime(2026, 12, 10)), [fixed()]),
      isNull,
    );
  });

  test('não avisa se a despesa existente não é fixa', () {
    expect(
      findRepeatedFixedExpense(draft(), [fixed(recurring: false)]),
      isNull,
    );
  });

  test('não avisa para receita', () {
    expect(findRepeatedFixedExpense(draft(isIncome: true), [fixed()]), isNull);
  });
}
