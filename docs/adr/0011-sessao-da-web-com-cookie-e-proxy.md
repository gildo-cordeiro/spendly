# 0011. Sessão da web com refresh token em cookie HttpOnly e proxy no Cloudflare Pages

- Status: Aceita
- Data: 2026-12-13

## Contexto

A web precisa manter a sessão entre recargas sem expor o refresh token ao JavaScript: um token
de 30 dias em `localStorage` ou `sessionStorage` vira de quem conseguir rodar script na página
(issue #20). O caminho é um cookie `HttpOnly`. Só que a web (`*.pages.dev`) e a API
(`*.run.app`) ficam em sites diferentes, e os navegadores bloqueiam ou limitam cookies de
terceiros (Safari sempre, Chrome e Firefox cada vez mais). O app mobile segue com o refresh
token no corpo e armazenamento seguro ([ADR 0009](0009-autenticacao-propria-com-jwt-e-refresh-rotativo.md)).

## Decisão

- **Proxy na mesma origem.** Uma Pages Function (`apps/web/functions/v1/[[path]].ts`) repassa
  `/v1/*` da web para a API, sem mudar caminho, corpo nem cookies. Para o navegador, web e API
  são o mesmo site; o cookie é primário. A origem da API vem da Variable `API_BASE_URL`, que o
  `web.yml` grava como `API_ORIGIN` no `wrangler.toml` na hora do deploy. Em desenvolvimento, o
  Vite faz o mesmo papel (`/v1` → `localhost:8080`).
- **Endpoints próprios da web** em `/v1/auth/web/{login,refresh,logout}`. Login e refresh
  devolvem só o access token e o usuário (`WebAuthTokens`) e gravam o refresh token no cookie
  `spendly_refresh`: `HttpOnly`, `Secure`, `SameSite=Strict`, `Path=/v1/auth/web`, com a mesma
  validade do token. Logout revoga a sessão e apaga o cookie. Os endpoints do mobile não mudam.
- **Access token só em memória**, numa `AuthSession` exposta por Context do React, sem biblioteca
  de estado nova. Ao abrir a web, um refresh restaura a sessão. Chamadas autenticadas renovam
  antes de o token vencer e, em 401, renovam uma vez e repetem.
- **Um refresh por vez**, inclusive entre abas (Web Locks API), porque reusar um refresh token
  já trocado encerra a sessão.
- O CORS da API continua sem credenciais: o navegador não faz chamadas entre sites. A origem da
  web segue em `CORS_ALLOWED_ORIGINS`, porque o navegador envia `Origin` em `POST` e o proxy o
  repassa.

## Alternativas consideradas

- Tokens só em memória: sem mudar a API, mas cada recarga pede login.
- Refresh token em `localStorage`: simples, mas qualquer XSS leva uma sessão de 30 dias.
- Cookie entre sites (`SameSite=None` com `allowCredentials`): bloqueado pelo Safari e frágil nos
  demais navegadores.
- Domínio próprio com web e API em subdomínios: resolveria sem proxy, mas custa dinheiro.

## Consequências

- Toda chamada da web passa pelas Pages Functions: o plano gratuito tem 100 mil requisições por
  dia, folgado para o uso do casal. Se apertar, um domínio próprio elimina o proxy.
- `VITE_API_BASE_URL` sai da web; o cliente gerado usa caminhos relativos.
- Deploys de prévia do Pages (`<hash>.spendly-web-cgr.pages.dev`) só falam com a API se a origem
  estiver em `CORS_ALLOWED_ORIGINS`.
- Com `wrangler.toml` no repositório, a configuração do projeto no Pages vem do arquivo: variáveis
  cadastradas no painel deixam de valer.
- A API passa a ver o IP do Cloudflare, não o do navegador, e o proxy repassa cabeçalhos
  `X-Forwarded-*` do cliente: um limite de tentativas por IP (#73) não pode confiar neles sem
  tratar isso (resolvido no [ADR 0075](0075-limite-de-tentativas-por-ip-e-limpeza-de-sessoes.md)).
- `SameSite=Strict` e o caminho restrito protegem refresh e logout de CSRF; as demais rotas usam
  `Authorization`, que outro site não consegue enviar.
