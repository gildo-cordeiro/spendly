create table salary_days (
  id uuid primary key,
  user_id uuid not null references users (id) on delete cascade,
  shared_account_id uuid references shared_accounts (id) on delete cascade,
  days varchar(32) not null
);

create unique index salary_days_personal_key
  on salary_days (user_id)
  where shared_account_id is null;

create unique index salary_days_shared_key
  on salary_days (shared_account_id)
  where shared_account_id is not null;
