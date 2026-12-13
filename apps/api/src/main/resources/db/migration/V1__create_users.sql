create table users (
  id uuid primary key,
  name varchar(100) not null,
  email varchar(254) not null,
  password_hash varchar(100) not null,
  email_verified_at timestamptz,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  constraint users_email_lowercase check (email = lower(email))
);

create unique index users_email_key on users (email);

create table email_verification_tokens (
  id uuid primary key,
  user_id uuid not null references users (id),
  token_hash varchar(64) not null,
  expires_at timestamptz not null,
  used_at timestamptz,
  created_at timestamptz not null
);

create unique index email_verification_tokens_token_hash_key on email_verification_tokens (token_hash);
create index email_verification_tokens_user_id_idx on email_verification_tokens (user_id);

-- A API conecta como dona das tabelas; RLS sem policies fecha o acesso pela Data API do Supabase.
alter table users enable row level security;
alter table email_verification_tokens enable row level security;
