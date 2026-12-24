create table device_tokens (
    id uuid primary key,
    user_id uuid not null references users (id) on delete cascade,
    token text not null unique,
    registered_at timestamptz not null
);

create index device_tokens_user_idx on device_tokens (user_id);

create table couple_alert_settings (
    id uuid primary key,
    user_id uuid not null unique references users (id) on delete cascade,
    enabled boolean not null default true,
    expenses boolean not null default true,
    incomes boolean not null default true,
    invoices boolean not null default true,
    show_amount boolean not null default true,
    updated_at timestamptz not null
);
