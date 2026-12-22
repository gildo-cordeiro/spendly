alter table recurring_expenses add column card_id uuid references cards (id);
create index recurring_expenses_card_id_idx on recurring_expenses (card_id) where card_id is not null;
