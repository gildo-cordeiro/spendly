create table monthly_plans (
  id uuid primary key,
  user_id uuid not null references users (id),
  plan_month date not null,
  income_cents bigint not null,
  needs_basis_points integer not null,
  wants_basis_points integer not null,
  savings_basis_points integer not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  constraint monthly_plans_income_positive check (income_cents > 0),
  constraint monthly_plans_month_first_day check (extract(day from plan_month) = 1),
  constraint monthly_plans_percentages_nonnegative
    check (needs_basis_points >= 0 and wants_basis_points >= 0 and savings_basis_points >= 0),
  constraint monthly_plans_percentages_sum check (needs_basis_points + wants_basis_points + savings_basis_points = 10000),
  constraint monthly_plans_user_month_key unique (user_id, plan_month)
);

alter table monthly_plans enable row level security;
