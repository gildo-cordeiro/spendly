alter table goals
  add column emergency_reserve boolean not null default false,
  add column reserve_target_months integer,
  add constraint goals_reserve_months check (
    (emergency_reserve and reserve_target_months between 1 and 36)
    or (not emergency_reserve and reserve_target_months is null)
  );

create unique index goals_one_active_reserve_idx
  on goals ((coalesce(shared_account_id, user_id)))
  where emergency_reserve and archived_at is null;

alter table goal_contributions
  drop constraint goal_contributions_amount_positive,
  add constraint goal_contributions_amount_nonzero check (amount_cents <> 0),
  add column note varchar(120),
  add column affects_balance boolean not null default true;

update goal_contributions set affects_balance = false;

create index goal_contributions_goal_date_idx on goal_contributions (goal_id, contribution_date);
