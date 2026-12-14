create table expenses (
  id uuid primary key,
  registered_by uuid not null references users (id),
  category_id uuid not null references categories (id),
  description varchar(120) not null,
  amount_cents bigint not null,
  payment_method varchar(10) not null,
  expense_date date not null,
  installment_count integer not null,
  scope varchar(10) not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  constraint expenses_amount_positive check (amount_cents > 0),
  constraint expenses_installment_count_range check (installment_count between 1 and 60),
  constraint expenses_payment_method_known check (payment_method in ('CREDIT', 'DEBIT', 'PIX', 'CASH', 'OTHER')),
  constraint expenses_scope_known check (scope in ('PERSONAL', 'SHARED'))
);

create index expenses_registered_by_date_idx on expenses (registered_by, expense_date);
create index expenses_category_id_idx on expenses (category_id);

alter table expenses enable row level security;
