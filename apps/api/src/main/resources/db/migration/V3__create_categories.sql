create table categories (
  id uuid primary key,
  user_id uuid not null references users (id),
  name varchar(50) not null,
  color varchar(7) not null,
  icon varchar(50) not null,
  budget_group varchar(20) not null,
  archived_at timestamptz,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  constraint categories_color_hex check (color ~ '^#[0-9A-F]{6}$'),
  constraint categories_budget_group_known check (budget_group in ('NEEDS', 'WANTS', 'SAVINGS', 'UNCLASSIFIED'))
);

create index categories_user_id_idx on categories (user_id);
create unique index categories_user_active_name_key on categories (user_id, lower(name)) where archived_at is null;

alter table categories enable row level security;

-- Categorias iniciais da spec para quem se cadastrou antes desta migração; os novos cadastros as recebem pela API.
insert into categories (id, user_id, name, color, icon, budget_group, created_at, updated_at)
select gen_random_uuid(), u.id, d.name, d.color, d.icon, d.budget_group, now(), now()
from users u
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
) as d (name, color, icon, budget_group);
