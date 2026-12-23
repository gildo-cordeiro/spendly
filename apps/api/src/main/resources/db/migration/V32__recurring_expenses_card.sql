alter table recurring_expenses add column card_id uuid references cards (id);
