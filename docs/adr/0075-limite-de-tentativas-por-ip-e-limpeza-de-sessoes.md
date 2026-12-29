# 0075. Limite de tentativas por IP e limpeza de sessões vencidas

- Status: aceito
- Data: 2026-12-29
- Issues: #73, #74
- Complementa: [0011](0011-sessao-da-web-com-cookie-e-proxy.md)

## Contexto

Login, cadastro, reenvio de verificação e pedido de nova senha são públicos. O login já tem bloqueio por e-mail
(5 senhas erradas, 15 minutos, no banco), mas nada impedia testar senhas em e-mails diferentes, criar contas em série ou
gastar a cota de 300 e-mails por dia do Brevo. Além disso, cada refresh grava um `refresh_tokens` e nada apagava os
vencidos, e o Postgres gratuito do Supabase tem pouco espaço.

## Decisão

**Limite por IP (#73).** Contador em memória, janela fixa, por rota e por IP, sem custo:

| Grupo | Rotas | Limite |
|---|---|---|
| login | `/v1/auth/login`, `/v1/auth/web/login` | 20 por 15 min |
| cadastro | `/v1/auth/register` | 5 por hora |
| e-mail | `/v1/auth/email-verification/resend`, `/v1/auth/password-reset/request` | 5 por hora |

O excesso responde 429 `TOO_MANY_REQUESTS` em Problem Details, com `Retry-After`. Os valores são configuráveis em
`spendly.auth.rate-limit.*`. O pedido de nova senha entrou junto porque também gasta e-mail.

**Qual IP.** O Cloud Run acrescenta o IP de quem conectou ao fim de `X-Forwarded-For`; o que vem antes é do cliente e
pode ser forjado, então só a última entrada vale (não se usa `forward-headers-strategy`, que pegaria a primeira). Na web
a API só vê o IP do Cloudflare, igual para todos. O proxy `/v1` manda então `CF-Connecting-IP` em
`X-Spendly-Client-IP`, junto de `X-Spendly-Proxy-Secret`; a API só aceita esse IP se o segredo conferir
(`PROXY_SHARED_SECRET`, comparação em tempo constante). O proxy apaga esses dois cabeçalhos se vierem do navegador.
Sem o segredo cadastrado tudo continua funcionando, mas os navegadores da web dividem o mesmo contador.

**Limpeza (#74).** `POST /internal/jobs/cleanup-sessions`, chamado uma vez por semana pelo workflow
`cleanup-sessions.yml` com o token OIDC do GitHub (mesmo mecanismo do ADR 0067; a API confere o workflow de cada tarefa).
Apaga, numa transação:

1. `refresh_tokens` vencidos há mais de 7 dias;
2. `auth_sessions` sem nenhum token restante e criadas há mais de 1 dia (revogadas ou abandonadas);
3. `login_attempts` com janela de mais de 1 dia e sem bloqueio vigente.

A migração V42 cria o índice em `refresh_tokens (expires_at)`.

## Alternativas consideradas

- Contador no banco, como o do e-mail: exato entre instâncias, mas gravaria no Postgres a cada tentativa, inclusive as
  de quem ataca. Em memória o limite vale por instância (o Cloud Run roda até 2), então o teto real é de até 2 vezes o
  valor; para o objetivo (frear tentativa em série e abuso de e-mail) basta.
- Confiar em `CF-Connecting-IP` ou no primeiro `X-Forwarded-For` sem segredo: qualquer um que chame a API direto
  forjaria o IP e escaparia do limite, ou bloquearia o IP de outra pessoa.
- Limpeza oportunista no login: custa uma consulta a mais em cada entrada e não roda se ninguém entra.

## Consequências

- Cadastre `PROXY_SHARED_SECRET` antes de publicar a API e a web: sem ele os navegadores da web dividem um único contador
  (o do Cloudflare). No Pages o segredo vai como variável do `wrangler.toml` gerado no deploy, visível só a quem tem acesso à
  conta do Cloudflare.
- Quem fica muito tempo atrás de um mesmo IP (rede de escritório, CGNAT) divide o limite; os valores foram escolhidos
  folgados para o uso real (duas pessoas).
- Um refresh token vencido já respondia `INVALID_REFRESH_TOKEN`; depois de apagado responde o mesmo, sem diferença para
  quem usa o app. A lista de sessões ativas continua igual, pois olha `last_used_at`.
- A primeira execução apaga linhas acumuladas desde o início da API em produção.
