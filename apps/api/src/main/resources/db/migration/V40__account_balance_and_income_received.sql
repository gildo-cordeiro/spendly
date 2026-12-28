alter table incomes
  add column received_on date;

create table account_balances (
  id uuid primary key,
  user_id uuid not null references users (id) on delete cascade,
  shared_account_id uuid references shared_accounts (id) on delete cascade,
  balance_cents bigint not null,
  set_at timestamptz not null,
  anchor_date date not null
);

create unique index account_balances_personal_key
  on account_balances (user_id)
  where shared_account_id is null;

create unique index account_balances_shared_key
  on account_balances (shared_account_id)
  where shared_account_id is not null;
