alter table categories
    add column monthly_limit_cents bigint check (monthly_limit_cents > 0);

alter table couple_alert_settings
    add column category_limits boolean not null default true;

create table category_limit_alerts (
    category_id uuid not null references categories (id) on delete cascade,
    month char(7) not null,
    threshold_basis_points int not null,
    sent_at timestamptz not null,
    primary key (category_id, month, threshold_basis_points)
);
