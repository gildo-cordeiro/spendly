create table expense_installments (
  id uuid primary key,
  expense_id uuid not null references expenses (id),
  number integer not null,
  amount_cents bigint not null,
  due_date date not null,
  paid_at timestamptz,
  constraint expense_installments_amount_positive check (amount_cents > 0),
  constraint expense_installments_number_positive check (number >= 1)
);

create unique index expense_installments_expense_number_key on expense_installments (expense_id, number);
create index expense_installments_due_date_idx on expense_installments (due_date);

alter table expense_installments enable row level security;

-- Até a V4 nada impedia menos de 1 centavo por parcela; essas compras passam a ter uma parcela por centavo.
update expenses set installment_count = amount_cents where amount_cents < installment_count;

alter table expenses add constraint expenses_amount_covers_installments check (amount_cents >= installment_count);

-- Mesma regra do InstallmentPlan: o resto da divisão em centavos vai para a 1ª parcela.
insert into expense_installments (id, expense_id, number, amount_cents, due_date)
select gen_random_uuid(),
       e.id,
       n,
       e.amount_cents / e.installment_count + case when n = 1 then e.amount_cents % e.installment_count else 0 end,
       (e.expense_date + make_interval(months => n - 1))::date
from expenses e
cross join lateral generate_series(1, e.installment_count) as n;
