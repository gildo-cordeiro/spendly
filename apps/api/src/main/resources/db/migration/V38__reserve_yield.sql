alter table goals
  add column cdi_percent integer not null default 100,
  add constraint goals_cdi_percent_range check (cdi_percent between 1 and 200);

alter table goal_contributions
  add column kind varchar(12) not null default 'DEPOSIT',
  add column income_id uuid references incomes (id) on delete set null,
  add constraint goal_contributions_kind_valid check (kind in ('DEPOSIT', 'WITHDRAWAL', 'YIELD'));

create index goal_contributions_income_idx on goal_contributions (income_id) where income_id is not null;

update goal_contributions set kind = 'WITHDRAWAL' where amount_cents < 0;

create table cdi_rates (
  rate_date date primary key,
  daily_rate numeric(14, 12) not null check (daily_rate > 0)
);
