create table recurring_occurrences (
  kind varchar(16) not null,
  recurring_id uuid not null,
  month date not null,
  primary key (kind, recurring_id, month),
  constraint recurring_occurrences_kind_valid check (kind in ('EXPENSE', 'INCOME'))
);

alter table recurring_occurrences enable row level security;
