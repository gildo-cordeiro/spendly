alter table expenses drop constraint expenses_scope_known;
alter table expenses drop column scope;

-- Categorias iniciais para as contas compartilhadas que já existem; as novas as recebem pela API.
insert into categories (id, user_id, shared_account_id, name, color, icon, budget_group, created_at, updated_at)
select gen_random_uuid(), a.created_by, a.id, d.name, d.color, d.icon, d.budget_group, now(), now()
from shared_accounts a
cross join (values
  ('Moradia', '#5275D8', 'home', 'NEEDS'),
  ('Alimentação', '#2E9E6B', 'shopping_cart', 'NEEDS'),
  ('Transporte', '#3A8FB7', 'directions_car', 'NEEDS'),
  ('Saúde', '#D9534F', 'medical_services', 'NEEDS'),
  ('Educação', '#6C5CE7', 'school', 'NEEDS'),
  ('Lazer', '#A995E8', 'sports_esports', 'WANTS'),
  ('Restaurantes', '#E67E22', 'restaurant', 'WANTS'),
  ('Compras pessoais', '#D46BA3', 'shopping_bag', 'WANTS'),
  ('Assinaturas', '#8E6CC9', 'subscriptions', 'WANTS'),
  ('Viagens', '#1FA2A6', 'flight', 'WANTS'),
  ('Reserva de emergência', '#C9A227', 'savings', 'SAVINGS'),
  ('Investimentos', '#4CAF50', 'trending_up', 'SAVINGS'),
  ('Outros', '#7A8199', 'category', 'UNCLASSIFIED')
) as d (name, color, icon, budget_group)
where not exists (
  select 1 from categories c
  where c.shared_account_id = a.id and c.name = d.name and c.archived_at is null
);
