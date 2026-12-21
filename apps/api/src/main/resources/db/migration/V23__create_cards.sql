create table cards (
  id uuid primary key,
  user_id uuid not null references users (id),
  shared_account_id uuid references shared_accounts (id),
  name varchar(50) not null,
  brand varchar(16) not null,
  last_digits varchar(4),
  color varchar(7) not null,
  closing_day integer not null,
  due_day integer not null,
  archived_at timestamptz,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  constraint cards_brand_known check (brand in ('VISA', 'MASTERCARD', 'ELO', 'AMEX', 'HIPERCARD', 'OTHER')),
  constraint cards_color_hex check (color ~ '^#[0-9A-F]{6}$'),
  constraint cards_last_digits_format check (last_digits is null or last_digits ~ '^[0-9]{4}$'),
  constraint cards_closing_day_range check (closing_day between 1 and 31),
  constraint cards_due_day_range check (due_day between 1 and 31)
);

create index cards_user_id_idx on cards (user_id);
create index cards_shared_account_id_idx on cards (shared_account_id) where shared_account_id is not null;
create unique index cards_user_active_name_key
  on cards (user_id, lower(name)) where archived_at is null and shared_account_id is null;
create unique index cards_shared_active_name_key
  on cards (shared_account_id, lower(name)) where archived_at is null and shared_account_id is not null;

alter table cards enable row level security;

alter table expenses add column card_id uuid references cards (id);
create index expenses_card_id_idx on expenses (card_id) where card_id is not null;
