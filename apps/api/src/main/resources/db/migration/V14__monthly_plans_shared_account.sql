alter table monthly_plans add column shared_account_id uuid references shared_accounts (id);

alter table monthly_plans drop constraint monthly_plans_user_month_key;
create unique index monthly_plans_user_month_key on monthly_plans (user_id, plan_month) where shared_account_id is null;
create unique index monthly_plans_shared_month_key
  on monthly_plans (shared_account_id, plan_month) where shared_account_id is not null;
