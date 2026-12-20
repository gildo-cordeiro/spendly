create table shared_account_invitations (
  id uuid primary key,
  shared_account_id uuid not null references shared_accounts (id),
  invited_by uuid not null references users (id),
  email varchar(254) not null,
  token_hash varchar(64) not null,
  status varchar(10) not null,
  created_at timestamptz not null,
  expires_at timestamptz not null,
  responded_at timestamptz,
  constraint shared_account_invitations_status_known
    check (status in ('PENDING', 'ACCEPTED', 'DECLINED', 'CANCELED')),
  constraint shared_account_invitations_token_hash_key unique (token_hash)
);

create unique index shared_account_invitations_one_pending_key
  on shared_account_invitations (shared_account_id) where status = 'PENDING';

alter table shared_account_invitations enable row level security;
