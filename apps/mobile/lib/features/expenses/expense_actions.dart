import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/api/api_failure.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../incomes/income_form_page.dart';
import 'expense_details_sheet.dart';
import 'expense_form_page.dart';
import 'expense_labels.dart';

mixin ExpenseActions<T extends StatefulWidget> on State<T> {
  ReferenceMonth get actionsMonth;

  DateTime actionsNow();

  Date? get actionsInitialDate => null;

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> openExpenseForm([Expense? expense]) async {
    final saved = await ExpenseFormPage.open(
      context,
      initialDate:
          actionsInitialDate ?? defaultExpenseDate(actionsMonth, actionsNow()),
      expense: expense,
    );
    if (saved == true && mounted) {
      showMessage('Despesa salva.');
    }
  }

  Future<void> openIncomeForm() async {
    final saved = await IncomeFormPage.open(
      context,
      initialDate:
          actionsInitialDate ?? defaultExpenseDate(actionsMonth, actionsNow()),
    );
    if (saved == true && mounted) {
      showMessage('Receita salva.');
    }
  }

  Future<void> confirmDeleteExpense(Expense expense) async {
    final repository = context.read<ExpenseRepository>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir despesa?'),
        content: Text(
          '"${expense.description}" e todas as parcelas serão excluídas.',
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
    if (confirmed != true || !mounted) {
      return;
    }
    String message;
    try {
      await repository.delete(expense.id);
      message = 'Despesa excluída.';
    } on ApiFailure catch (failure) {
      message = failure.message;
    }
    if (mounted) {
      showMessage(message);
    }
  }

  Future<void> moveExpense(Expense expense, String targetProfile) async {
    final repository = context.read<ExpenseRepository>();
    final destination = profileLabel(targetProfile);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Mover para o $destination?'),
        content: Text(
          '"${expense.description}" passa a valer no perfil $destination, com '
          'a categoria de mesmo nome${expense.card == null ? '' : ' e o cartão '
                    'de mesmo nome'}. ${expense.card == null ? '' : 'Sem cartão '
                    'com esse nome no $destination, a despesa fica sem cartão e '
                    'as parcelas passam a vencer na data da compra.'}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Mover'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    String message;
    try {
      await repository.move(expense.id, targetProfile: targetProfile);
      message = 'Despesa movida para o ${profileLabel(targetProfile)}.';
    } on ApiFailure catch (failure) {
      message = failure.message;
    }
    if (mounted) {
      showMessage(message);
    }
  }

  void openExpenseDetails(Expense expense) {
    final repository = context.read<ExpenseRepository>();
    final target = repository.profile == 'COUPLE' ? 'PERSONAL' : 'COUPLE';
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => ExpenseDetailsSheet(
        expense: expense,
        onEdit: () {
          Navigator.of(sheetContext).pop();
          openExpenseForm(expense);
        },
        onDelete: () {
          Navigator.of(sheetContext).pop();
          confirmDeleteExpense(expense);
        },
        moveLabel: repository.coupleAvailable
            ? 'Mover para o ${profileLabel(target)}'
            : null,
        onMove: () {
          Navigator.of(sheetContext).pop();
          moveExpense(expense, target);
        },
      ),
    );
  }
}
