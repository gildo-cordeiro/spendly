create table auth_sessions (
  id uuid primary key,
  user_id uuid not null references users (id),
  device_name varchar(100),
  created_at timestamptz not null,
  last_used_at timestamptz not null,
  revoked_at timestamptz
);

create index auth_sessions_user_id_idx on auth_sessions (user_id);

create table refresh_tokens (
  id uuid primary key,
  session_id uuid not null references auth_sessions (id),
  token_hash varchar(64) not null,
  expires_at timestamptz not null,
  used_at timestamptz,
  created_at timestamptz not null
);

create unique index refresh_tokens_token_hash_key on refresh_tokens (token_hash);
create index refresh_tokens_session_id_idx on refresh_tokens (session_id);

alter table auth_sessions enable row level security;
alter table refresh_tokens enable row level security;
