create table recurring_expenses (
  id uuid primary key,
  user_id uuid not null references users (id),
  shared_account_id uuid references shared_accounts (id),
  category_id uuid not null references categories (id),
  description varchar(120) not null,
  amount_cents bigint not null,
  day_of_month integer not null,
  active boolean not null default true,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  constraint recurring_expenses_amount_positive check (amount_cents > 0),
  constraint recurring_expenses_day_valid check (day_of_month between 1 and 31)
);

create index recurring_expenses_user_idx on recurring_expenses (user_id) where shared_account_id is null;
create index recurring_expenses_shared_account_idx on recurring_expenses (shared_account_id) where shared_account_id is not null;

alter table recurring_expenses enable row level security;
