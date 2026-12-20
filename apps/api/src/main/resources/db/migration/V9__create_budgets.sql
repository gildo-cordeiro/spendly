create table budgets (
  id uuid primary key,
  user_id uuid not null references users (id),
  budget_month date not null,
  amount_cents bigint not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  constraint budgets_amount_positive check (amount_cents > 0),
  constraint budgets_month_first_day check (extract(day from budget_month) = 1),
  constraint budgets_user_month_key unique (user_id, budget_month)
);

alter table budgets enable row level security;
