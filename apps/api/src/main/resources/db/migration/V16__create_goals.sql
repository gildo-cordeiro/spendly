create table goals (
  id uuid primary key,
  user_id uuid not null references users (id),
  shared_account_id uuid references shared_accounts (id),
  name varchar(80) not null,
  target_cents bigint not null,
  deadline date,
  archived_at timestamptz,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  constraint goals_target_positive check (target_cents > 0)
);

create index goals_user_idx on goals (user_id) where shared_account_id is null;
create index goals_shared_account_idx on goals (shared_account_id) where shared_account_id is not null;

create table goal_contributions (
  id uuid primary key,
  goal_id uuid not null references goals (id) on delete cascade,
  registered_by uuid not null references users (id),
  amount_cents bigint not null,
  contribution_date date not null,
  created_at timestamptz not null,
  constraint goal_contributions_amount_positive check (amount_cents > 0)
);

create index goal_contributions_goal_idx on goal_contributions (goal_id);

alter table goals enable row level security;
alter table goal_contributions enable row level security;
