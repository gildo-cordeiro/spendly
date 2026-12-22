alter table expenses
  add column first_installment_number integer not null default 1,
  add constraint expenses_first_installment_number_range
    check (first_installment_number between 1 and installment_count);
