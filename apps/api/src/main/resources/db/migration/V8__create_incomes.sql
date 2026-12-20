create table incomes (
  id uuid primary key,
  user_id uuid not null references users (id),
  description varchar(120) not null,
  amount_cents bigint not null,
  income_date date not null,
  reference_month date not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  constraint incomes_amount_positive check (amount_cents > 0),
  constraint incomes_reference_month_first_day check (extract(day from reference_month) = 1)
);

create index incomes_user_reference_month_idx on incomes (user_id, reference_month);

alter table incomes enable row level security;

alter table users add column income_tracking_enabled boolean not null default false;
