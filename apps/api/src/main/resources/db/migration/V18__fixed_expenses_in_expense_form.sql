alter table recurring_expenses
  add column payment_method varchar(10) not null default 'OTHER',
  add column last_generated_month date not null default date_trunc('month', now())::date,
  add constraint recurring_expenses_payment_method_known check (payment_method in ('CREDIT', 'DEBIT', 'PIX', 'CASH', 'OTHER'));

alter table expenses add column recurring_expense_id uuid references recurring_expenses (id);

create index expenses_recurring_expense_idx on expenses (recurring_expense_id) where recurring_expense_id is not null;

alter table recurring_expenses
  alter column payment_method drop default,
  alter column last_generated_month drop default;
