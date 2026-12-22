create table login_attempts (
  email varchar(254) primary key,
  failures integer not null,
  window_started_at timestamptz not null,
  locked_until timestamptz
);

create index login_attempts_window_started_at_idx on login_attempts (window_started_at);

alter table login_attempts enable row level security;
