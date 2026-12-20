create table shared_accounts (
  id uuid primary key,
  name varchar(60) not null,
  created_by uuid not null references users (id),
  created_at timestamptz not null
);

create table shared_account_members (
  id uuid primary key,
  shared_account_id uuid not null references shared_accounts (id),
  user_id uuid not null references users (id),
  role varchar(10) not null,
  joined_at timestamptz not null,
  constraint shared_account_members_role_known check (role in ('ADMIN', 'MEMBER')),
  constraint shared_account_members_account_user_key unique (shared_account_id, user_id)
);

create unique index shared_account_members_user_id_key on shared_account_members (user_id);

alter table shared_accounts enable row level security;
alter table shared_account_members enable row level security;

alter table categories add column shared_account_id uuid references shared_accounts (id);
alter table expenses add column shared_account_id uuid references shared_accounts (id);
alter table incomes add column shared_account_id uuid references shared_accounts (id);
alter table budgets add column shared_account_id uuid references shared_accounts (id);

create index categories_shared_account_id_idx on categories (shared_account_id) where shared_account_id is not null;
create index expenses_shared_account_id_idx on expenses (shared_account_id) where shared_account_id is not null;
create index incomes_shared_account_id_idx on incomes (shared_account_id) where shared_account_id is not null;

drop index categories_user_active_name_key;
create unique index categories_user_active_name_key
  on categories (user_id, lower(name)) where archived_at is null and shared_account_id is null;
create unique index categories_shared_active_name_key
  on categories (shared_account_id, lower(name)) where archived_at is null and shared_account_id is not null;

alter table budgets drop constraint budgets_user_month_key;
create unique index budgets_user_month_key on budgets (user_id, budget_month) where shared_account_id is null;
create unique index budgets_shared_month_key
  on budgets (shared_account_id, budget_month) where shared_account_id is not null;
