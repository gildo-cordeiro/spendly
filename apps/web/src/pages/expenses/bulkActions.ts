import type { ExpenseRequest, MonthlyExpense } from "@spendly/api-client";
import { toFailure } from "./useApiResource";
import type { ExpensesGateway } from "./expensesGateway";

export type BulkResult = {
  done: number;
  skipped: number;
  failures: string[];
  failedKeys: string[];
};

export function hasPaidInstallment(row: MonthlyExpense): boolean {
  return row.expense.installments.some((installment) => installment.paid);
}

function uniqueByExpense(rows: MonthlyExpense[]): MonthlyExpense[] {
  const seen = new Set<string>();
  return rows.filter((row) => {
    if (seen.has(row.expense.id)) return false;
    seen.add(row.expense.id);
    return true;
  });
}

function requestWithCategory(
  row: MonthlyExpense,
  categoryId: string,
): ExpenseRequest {
  const { expense } = row;
  return {
    description: expense.description,
    amountCents: expense.amountCents,
    categoryId,
    paymentMethod: expense.paymentMethod,
    date: expense.date,
    installmentCount: expense.installmentCount,
    firstInstallmentNumber:
      expense.firstInstallmentNumber > 1
        ? expense.firstInstallmentNumber
        : undefined,
    amountType: expense.installmentCount > 1 ? "TOTAL" : undefined,
    recurring: expense.recurring,
    recurringUntil: expense.recurringUntil,
    recurringScope: expense.recurring ? "THIS" : undefined,
    cardId: expense.card?.id,
  };
}

async function runEach(
  rows: MonthlyExpense[],
  action: (row: MonthlyExpense) => Promise<void>,
  skipped: number,
): Promise<BulkResult> {
  const result: BulkResult = { done: 0, skipped, failures: [], failedKeys: [] };
  for (const row of rows) {
    try {
      await action(row);
      result.done += 1;
    } catch (error) {
      result.failedKeys.push(`${row.expense.id}:${row.installment.number}`);
      result.failures.push(
        `${row.expense.description}: ${toFailure(error).message}`,
      );
    }
  }
  return result;
}

export function changeCategory(
  gateway: ExpensesGateway,
  rows: MonthlyExpense[],
  categoryId: string,
): Promise<BulkResult> {
  const targets = uniqueByExpense(rows).filter(
    (row) => row.expense.category.id !== categoryId,
  );
  return runEach(
    targets,
    async (row) => {
      await gateway.updateExpense(
        row.expense.id,
        requestWithCategory(row, categoryId),
      );
    },
    uniqueByExpense(rows).length - targets.length,
  );
}

export function setPaid(
  gateway: ExpensesGateway,
  rows: MonthlyExpense[],
  paid: boolean,
): Promise<BulkResult> {
  const targets = rows.filter((row) => row.installment.paid !== paid);
  return runEach(
    targets,
    (row) =>
      paid
        ? gateway
            .payInstallment(row.expense.id, row.installment.number)
            .then(() => undefined)
        : gateway
            .unpayInstallment(row.expense.id, row.installment.number)
            .then(() => undefined),
    rows.length - targets.length,
  );
}

export function deleteMany(
  gateway: ExpensesGateway,
  rows: MonthlyExpense[],
): Promise<BulkResult> {
  const unique = uniqueByExpense(rows);
  const targets = unique.filter((row) => !hasPaidInstallment(row));
  return runEach(
    targets,
    (row) => gateway.deleteExpense(row.expense.id),
    unique.length - targets.length,
  );
}
