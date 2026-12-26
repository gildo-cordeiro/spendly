alter table goal_contributions
  add column automatic boolean not null default false;

create unique index goal_contributions_automatic_date_key
  on goal_contributions (goal_id, contribution_date) where automatic;

alter table couple_alert_settings
  add column reserve_yield boolean not null default true;
