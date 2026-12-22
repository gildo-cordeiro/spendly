alter table auth_sessions add column oauth_client_id uuid references oauth_clients (id);
