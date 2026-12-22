create table oauth_clients (
  id uuid primary key,
  name varchar(100) not null,
  redirect_uris text[] not null,
  created_at timestamptz not null
);

create table oauth_authorization_codes (
  id uuid primary key,
  code_hash varchar(64) not null,
  client_id uuid not null references oauth_clients (id),
  user_id uuid not null references users (id),
  redirect_uri varchar(500) not null,
  code_challenge varchar(128) not null,
  expires_at timestamptz not null,
  used_at timestamptz,
  created_at timestamptz not null
);

create unique index oauth_authorization_codes_code_hash_key on oauth_authorization_codes (code_hash);
create index oauth_authorization_codes_user_id_idx on oauth_authorization_codes (user_id);

alter table oauth_clients enable row level security;
alter table oauth_authorization_codes enable row level security;
