# Spendly por IA (MCP)

A API expõe um servidor MCP em `/mcp`, para lançar e consultar finanças conversando com uma IA. Decisão em
[ADR 0047](adr/0047-servidor-mcp-e-login-oauth.md).

## Conectar no Claude

1. No Claude, abra Configurações, Conectores, Adicionar conector personalizado.
2. URL: `<URL pública da API>/mcp` (a do Cloud Run, a mesma de `API_BASE_URL`).
3. O Claude abre a tela de autorização do Spendly (`/autorizar`, na web). Se você já está logado naquele navegador,
   basta conferir o pedido e clicar em Autorizar; senão, entre com e-mail e senha antes. Recusar também está lá.

Para desconectar, revogue a sessão "Claude (...)" na lista de sessões do Spendly (o token atual vale até 15 min).

## Ferramentas

| Ferramenta | O que faz |
|---|---|
| `list_categories`, `list_cards` | Ids de categoria e cartão para lançar |
| `list_expenses` | Despesas do mês, para não duplicar |
| `create_expense` | Uma despesa, à vista ou parcelada |
| `create_expenses` | Várias de uma vez, tudo ou nada (compras de uma fatura) |
| `create_income` | Uma receita |
| `get_monthly_summary` | Resumo do mês (todos os cálculos vêm da API) |

Toda ferramenta recebe `profile` (`PERSONAL` ou `COUPLE`). Valores em centavos. Compra parcelada em andamento (ex.: 3 de
10): `installmentCount` 10 e `firstInstallmentNumber` 3. Editar e excluir não existem nesta versão.

As ferramentas de lançar recusam compra igual a uma já lançada (mesma descrição, valor, data e pagamento) até o usuário
confirmar (`confirmDuplicates`). O login erra 5 vezes e bloqueia o e-mail por 15 minutos ([ADR 0048](adr/0048-limite-de-tentativas-de-login-no-banco.md)).

## Configuração

| Variável | Para quê |
|---|---|
| `MCP_PUBLIC_BASE_URL` | Endereço público da API nos metadados OAuth (padrão: URL do Cloud Run) |
| `MCP_CONSENT_URL` | Tela de autorização da web, ex.: `https://spendly-web-cgr.pages.dev/autorizar`. Vazia: a API mostra a própria página de login. Defina só depois de a web estar publicada (GitHub Variable com o mesmo nome) |

Rotas públicas de login: `/.well-known/oauth-*`, `/oauth/register`, `/oauth/authorize`, `/oauth/token`.
