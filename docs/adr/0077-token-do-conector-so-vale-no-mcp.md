# 0077. Token do conector só vale no MCP, e o login OAuth ganha limite e limpeza

- Status: aceito
- Data: 2026-12-30
- Issue: #266
- Complementa: [0047](0047-servidor-mcp-e-login-oauth.md), [0075](0075-limite-de-tentativas-por-ip-e-limpeza-de-sessoes.md)

## Contexto

O conector do Claude entra por OAuth e recebe o mesmo tipo de token do app: um access JWT de 15 minutos e um refresh
opaco. Esse token abria qualquer rota da API (senha, sessões, convites do casal), embora o MCP deixe isso de fora de
propósito, e o token do app abria o `/mcp`. O refresh do conector não conferia de qual cliente OAuth ele era, o
`/oauth/register` e o `/oauth/token` não tinham limite, e clientes e códigos de autorização vencidos ficavam para sempre
no banco gratuito.

## Decisão

**Escopo.** O access token de uma sessão criada pelo conector (`auth_sessions.oauth_client_id` preenchido) leva
`scope: "mcp"`; o token das demais sessões não leva. Um filtro depois da leitura do bearer aplica a regra:

- `/mcp` só aceita token com o escopo `mcp`; sem ele responde 401 `invalid_token`, que faz o cliente renovar;
- qualquer outra rota recusa token com o escopo `mcp` (403).

O escopo sai da sessão a cada emissão, então a sessão que o Claude já tem passa a receber tokens com escopo no próximo
refresh, sem reconectar.

**Refresh preso ao cliente.** `/oauth/token` com `refresh_token` só aceita um refresh cuja sessão pertence ao
`client_id` informado, e `/v1/auth/refresh` (app e web) só aceita refresh de sessão que não é do conector. Divergência
responde como refresh inválido, sem revogar a sessão.

**Limite por IP**, no mesmo contador do [ADR 0075](0075-limite-de-tentativas-por-ip-e-limpeza-de-sessoes.md):

| Rota | Limite |
|---|---|
| `POST /oauth/authorize` (senha) | divide o limite do login: 20 por 15 min |
| `POST /oauth/register` | 10 por hora |
| `POST /oauth/token` | 600 por 15 min |

Configurável em `spendly.auth.rate-limit.oauth-*`. A página `GET /oauth/authorize` não conta.

**Limpeza.** A tarefa semanal `cleanup-sessions` passa a apagar também `oauth_authorization_codes` vencidos há mais de
1 dia e `oauth_clients` com mais de 30 dias sem nenhuma sessão nem código (prazo longo para o Claude não ficar com um cliente já apagado).

**Duplicidade.** A recusa de compra igual a uma já lançada (`confirmDuplicates`) já existia. Faltava fechar a janela de
duas chamadas simultâneas: `create_expense` e `create_expenses` agora tomam um lock consultivo do Postgres por dono
(usuário ou conta do casal) até o fim da transação, e a segunda chamada enxerga o lançamento da primeira. Compras
iguais de verdade continuam possíveis com `confirmDuplicates=true`. Nenhuma ferramenta mudou de assinatura.

## Alternativas consideradas

- Chave de idempotência por chamada: exigiria a IA gerar e repetir uma chave e uma tabela para guardá-la, e muda a
  assinatura das ferramentas (o conector precisaria ser reconectado). A comparação por descrição, valor, data e forma de
  pagamento já cobre a repetição e não depende da IA.
- `aud` com a URL do `/mcp` além do escopo: a API é o único servidor de recursos, então o escopo basta.
- Escopos finos por ferramenta (somente leitura): fora do pedido; o conector faz tudo o que o usuário faz no app.

## Consequências

- Sem migração. Os tokens emitidos antes do deploy (até 15 min) perdem o acesso ao `/mcp` e o Claude renova sozinho; o
  conector não precisa ser reconectado.
- Ferramentas de teste que chamam `/mcp` com token comum deixam de funcionar: use a conexão OAuth.
- O conector chama a API a partir dos servidores da Anthropic, então o IP pode ser compartilhado com outros usuários do Claude: por isso o limite do token é folgado (600) e o do registro (10 por hora) só pega abuso.
- Quem refaz a conexão várias vezes seguidas pode bater em 10 registros por hora no mesmo IP.
