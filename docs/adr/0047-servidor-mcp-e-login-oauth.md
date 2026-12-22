# 0047. Servidor MCP na API e login OAuth próprio

- Status: aceito
- Data: 2026-12-22
- Complementa: [0009](0009-autenticacao-propria-com-jwt-e-refresh-rotativo.md), [0042](0042-perfil-ativo-resolvido-em-um-lugar.md)

## Contexto

O Gildo quer lançar despesas e receitas conversando com uma IA, inclusive a partir de uma fatura (PDF ou foto lida
pela própria IA). O padrão aberto para isso é o MCP. O Claude só aceita conector próprio com servidor público em HTTPS e
login OAuth 2.1 (PKCE, registro dinâmico de cliente e refresh token). Tudo precisa caber em planos gratuitos.

## Decisão

- **MCP dentro da API**, em `/mcp`, com Spring AI MCP Server (transporte stateless, sem sessão em memória, que combina
  com o Cloud Run escalando a zero). As ferramentas ficam no pacote `mcp` e chamam os mesmos serviços dos controllers, então
  as regras financeiras continuam só na API.
- **Ferramentas:** a 1ª versão só lançava e consultava. A pedido do Gildo, o conector passou a fazer o que o app faz:
  editar e excluir despesas e receitas, pagar parcela, mover entre perfis, categorias, cartões, planejamento 50/30/20,
  histórico e metas (lista em [docs/mcp.md](../mcp.md)). Senha, sessões e vínculo da conta do casal ficam fora, por
  segurança. Todas chamam os mesmos serviços dos controllers, então as regras (parcela paga bloqueia, permissões) valem igual.
- **Perfil em cada chamada.** `profile` (`PERSONAL` ou `COUPLE`) é obrigatório nas ferramentas; sem ele a chamada falha e a
  IA pergunta. Valores sempre em centavos. A IA lê a fatura; a API só recebe as compras já extraídas, e `list_expenses`
  permite checar o que já foi lançado (inclusive por notificação do banco) antes de salvar.
- **Login OAuth próprio**, no pacote `oauth`, reaproveitando as sessões do ADR 0009: `/.well-known/oauth-*`,
  `POST /oauth/register` (cliente público, só redirect `https` de hosts permitidos (`spendly.mcp.allowed-redirect-hosts`: claude.ai, claude.com e chatgpt.com) ou localhost), `/oauth/authorize` (tela de e-mail e senha
  da própria API, PKCE `S256` obrigatório), `/oauth/token` (`authorization_code` e `refresh_token`). Cada conexão cria uma
  `auth_session` chamada "Claude (…)", com o mesmo JWT e refresh com rotação do app. Desconectar é revogar a sessão na
  lista de sessões. Código de autorização: 60 s, uso único, guardado só como hash (V26).
- **Tela de autorização na web** (`/autorizar`, `apps/web`): com `MCP_CONSENT_URL` definida, `GET /oauth/authorize` valida o
  pedido e redireciona para a web, que usa a sessão normal do Spendly (ou o login de sempre) e mostra o nome do
  aplicativo, o host de retorno e o que será liberado, com **Autorizar** e **Recusar**. A decisão vai para
  `GET/POST /v1/oauth/consent` (JWT do usuário, no contrato OpenAPI); ter sessão aberta não autoriza nada, só o clique. `auth_sessions.oauth_client_id` (V28) marca a sessão de um conector, e essa sessão não pode autorizar outros aplicativos. A
  página de e-mail e senha da própria API continua como fallback enquanto a variável estiver vazia (API e web têm deploys
  separados) e serve a clientes sem navegador com sessão. A tela leva `X-Frame-Options: DENY` e `frame-ancestors 'none'`.
- Os endpoints OAuth respondem no formato do RFC 6749 (`error` e `error_description`), não em `ProblemDetail`, porque os
  clientes OAuth exigem esse formato; o tratamento fica no próprio controller. O restante da API segue o
  `GlobalExceptionHandler`.
- `spendly.mcp.public-base-url` (`MCP_PUBLIC_BASE_URL`) define o endereço público usado nos metadados; o padrão é a URL do
  Cloud Run.

## Consequências

- O access token revogado continua válido até expirar (15 min), porque o JWT é validado sem consultar o banco.
- O registro de cliente é aberto (exigência do fluxo do Claude). A tela de login mostra o nome do aplicativo e só aceita
  redirects registrados, mas não há limite por IP; fica no mesmo follow-up de limite de tentativas do login (#73).
- Os lançamentos pedidos passam pela IA (e pelo provedor dela), não só pelo Spendly.
- Outras IAs (ChatGPT, Gemini) devem conectar com o mesmo servidor quando liberarem conector próprio; pode haver ajuste no
  login.
- O token do OAuth é o JWT comum da API, sem escopo próprio, e o refresh não é amarrado ao cliente que o recebeu. Escopo
  `mcp` e vínculo cliente-sessão, limite por IP, limpeza de clientes e códigos expirados e chave de idempotência nos
  lançamentos ficam como follow-up.
