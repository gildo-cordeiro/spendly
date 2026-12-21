create table recurring_incomes (
  id uuid primary key,
  user_id uuid not null references users (id),
  shared_account_id uuid references shared_accounts (id),
  category_id uuid references categories (id),
  description varchar(120) not null,
  amount_cents bigint not null,
  day_of_month integer not null,
  last_generated_month date not null,
  active boolean not null default true,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  constraint recurring_incomes_amount_positive check (amount_cents > 0),
  constraint recurring_incomes_day_valid check (day_of_month between 1 and 31)
);

create index recurring_incomes_user_idx on recurring_incomes (user_id) where shared_account_id is null;
create index recurring_incomes_shared_account_idx on recurring_incomes (shared_account_id) where shared_account_id is not null;

alter table recurring_incomes enable row level security;

alter table incomes add column recurring_income_id uuid references recurring_incomes (id);
create index incomes_recurring_income_idx on incomes (recurring_income_id) where recurring_income_id is not null;
