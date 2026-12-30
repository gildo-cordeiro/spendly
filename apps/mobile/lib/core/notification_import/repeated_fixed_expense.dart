import 'package:equatable/equatable.dart';
import 'package:spendly_api/spendly_api.dart';

import 'purchase_draft.dart';

class RepeatedFixedExpense extends Equatable {
  const RepeatedFixedExpense({
    required this.description,
    required this.amountCents,
    required this.dueDate,
    this.cardName,
  });

  final String description;
  final int amountCents;
  final Date dueDate;
  final String? cardName;

  @override
  List<Object?> get props => [description, amountCents, dueDate, cardName];
}

const _maxDaysApart = 5;

RepeatedFixedExpense? findRepeatedFixedExpense(
  PurchaseDraft draft,
  Iterable<MonthlyExpense> candidates,
) {
  if (draft.isIncome) {
    return null;
  }
  final draftTokens = _tokens(draft.description);
  final draftDay = DateTime.utc(
    draft.date.year,
    draft.date.month,
    draft.date.day,
  );
  for (final candidate in candidates) {
    final expense = candidate.expense;
    final installment = candidate.installment;
    if (!expense.recurring || installment.amountCents != draft.amountCents) {
      continue;
    }
    final due = installment.dueDate;
    final daysApart = DateTime.utc(
      due.year,
      due.month,
      due.day,
    ).difference(draftDay).inDays.abs();
    if (daysApart > _maxDaysApart ||
        !_similar(draftTokens, _tokens(expense.description))) {
      continue;
    }
    return RepeatedFixedExpense(
      description: expense.description,
      amountCents: installment.amountCents,
      dueDate: due,
      cardName: expense.card?.name,
    );
  }
  return null;
}

bool _similar(Set<String> a, Set<String> b) {
  if (a.isEmpty || b.isEmpty) {
    return false;
  }
  return a.containsAll(b) || b.containsAll(a);
}

Set<String> _tokens(String text) {
  const accents = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'é': 'e', 'ê': 'e', 'í': 'i', //
    'ó': 'o', 'ô': 'o', 'õ': 'o', 'ú': 'u', 'ç': 'c',
  };
  final plain = text
      .toLowerCase()
      .split('')
      .map((char) => accents[char] ?? char)
      .join();
  return plain
      .split(RegExp('[^a-z0-9]+'))
      .where((token) => token.isNotEmpty)
      .toSet();
}
