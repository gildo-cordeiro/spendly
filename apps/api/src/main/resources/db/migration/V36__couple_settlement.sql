alter table expenses add column paid_by uuid references users (id);
update expenses set paid_by = registered_by;
alter table expenses alter column paid_by set not null;

alter table recurring_expenses add column paid_by uuid references users (id);

create table settlement_settings (
    shared_account_id uuid primary key references shared_accounts (id) on delete cascade,
    enabled boolean not null,
    updated_at timestamptz not null
);

create table settlement_rules (
    id uuid primary key,
    shared_account_id uuid not null references shared_accounts (id) on delete cascade,
    effective_month date not null,
    split_mode varchar(16) not null,
    custom_user_id uuid references users (id),
    custom_basis_points integer,
    created_at timestamptz not null,
    constraint settlement_rules_first_day check (extract(day from effective_month) = 1),
    constraint settlement_rules_mode check (split_mode in ('EQUAL', 'INCOME', 'CUSTOM')),
    constraint settlement_rules_custom check (
        (split_mode = 'CUSTOM' and custom_user_id is not null and custom_basis_points between 1 and 9999)
        or (split_mode <> 'CUSTOM' and custom_user_id is null and custom_basis_points is null)
    ),
    constraint settlement_rules_account_month_unique unique (shared_account_id, effective_month)
);

create table settlement_payments (
    id uuid primary key,
    shared_account_id uuid not null references shared_accounts (id) on delete cascade,
    payer_id uuid not null references users (id),
    receiver_id uuid not null references users (id),
    amount_cents bigint not null check (amount_cents > 0),
    reference_month date not null,
    settled_on date not null,
    note varchar(200),
    created_by uuid not null references users (id),
    created_at timestamptz not null,
    constraint settlement_payments_first_day check (extract(day from reference_month) = 1),
    constraint settlement_payments_distinct check (payer_id <> receiver_id)
);

create index settlement_payments_account_idx on settlement_payments (shared_account_id, reference_month);
