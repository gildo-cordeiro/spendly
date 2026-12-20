create table password_reset_tokens (
  id uuid primary key,
  user_id uuid not null references users (id),
  token_hash varchar(64) not null,
  expires_at timestamptz not null,
  used_at timestamptz,
  created_at timestamptz not null
);

create unique index password_reset_tokens_token_hash_key on password_reset_tokens (token_hash);
create index password_reset_tokens_user_id_idx on password_reset_tokens (user_id);

alter table password_reset_tokens enable row level security;
