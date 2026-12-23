alter table recurring_expenses add column start_month date;

update recurring_expenses r
set start_month = coalesce(
  (select date_trunc('month', min(e.expense_date))::date from expenses e where e.recurring_expense_id = r.id),
  r.last_generated_month
);

alter table recurring_expenses alter column start_month set not null;
