alter table categories add column kind text not null default 'EXPENSE';
alter table categories add constraint categories_kind_known check (kind in ('EXPENSE', 'INCOME'));

drop index categories_user_active_name_key;
create unique index categories_user_active_name_key
  on categories (user_id, kind, lower(name)) where archived_at is null and shared_account_id is null;
drop index categories_shared_active_name_key;
create unique index categories_shared_active_name_key
  on categories (shared_account_id, kind, lower(name)) where archived_at is null and shared_account_id is not null;

alter table incomes add column category_id uuid references categories (id);
create index incomes_category_id_idx on incomes (category_id) where category_id is not null;

insert into categories (id, user_id, shared_account_id, name, color, icon, budget_group, kind, created_at, updated_at)
select gen_random_uuid(), owners.user_id, owners.shared_account_id, d.name, d.color, d.icon, 'UNCLASSIFIED', 'INCOME',
       now(), now()
from (
  select id as user_id, null::uuid as shared_account_id from users
  union all
  select (array_agg(user_id order by user_id::text))[1], shared_account_id from categories where shared_account_id is not null group by shared_account_id
) owners
cross join (values
  ('Salário', '#2E9E6B', 'payments'),
  ('Extra', '#3A8FB7', 'add_card'),
  ('Rendimento', '#C9A227', 'trending_up')
) as d (name, color, icon);
