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
| `list_categories`, `list_cards`, `list_couple_members` | Ids de categoria, cartão (com `includeArchived`) e das duas pessoas do casal |
| `list_expenses`, `list_daily_expenses`, `get_expense` | Despesas do mês, do dia e uma com suas parcelas |
| `create_expense`, `create_expenses` | Uma despesa ou várias de uma vez, tudo ou nada (compras de uma fatura); `recurring` cria fixa e `recurringUntil` (AAAA-MM) define o último mês; `note` guarda uma observação livre de até 500 caracteres; `paidBy` (id de `list_couple_members`) diz quem pagou no Casal, para o acerto de contas; `paid` marca como paga (ausente: Pix, débito e dinheiro à vista entram pagos, crédito, parcelada e fixa ficam pendentes) |
| `update_expense` | Altera só os campos informados (inclusive `firstInstallmentNumber` para incluir parcelas anteriores, `paidBy` e `note`; `note` vazia remove a observação) |
| `delete_expense`, `pay_installment`, `unpay_installment`, `move_expense` | Exclui, marca/desmarca parcela paga, move entre Pessoal e Casal |
| `create_income`, `list_incomes`, `update_income`, `delete_income` | Receitas, inclusive fixas |
| `get_account_balance`, `start_account_balance`, `mark_income_received` | Ponto de partida do "Saldo livre" (saldo da conta e receitas que já caíram) e "Já caiu" de uma receita futura |
| `get_salary_days`, `set_salary_days` | Dias de salário do "Saldo livre" (padrão 15 e 30) e sugestões pelas receitas fixas de Salário |
| `create_category`, `update_category`, `archive_category`, `unarchive_category`, `delete_category`, `get_category_spending` | Categorias e gasto por categoria |
| `create_card`, `update_card`, `archive_card`, `unarchive_card`, `pay_card_invoice`, `unpay_card_invoice` | Cartões e pagamento da fatura (por mês de vencimento) |
| `get_monthly_summary`, `get_plan`, `set_plan`, `repeat_previous_plan`, `delete_plan`, `get_history`, `get_month_distribution`, `get_installment_schedule` | Resumo, planejamento 50/30/20, histórico e parcelas por mês, com os totais por cartão (todos os cálculos vêm da API); no Casal, no mês corrente, o resumo traz `spendable`, saldo livre até o próximo salário ([ADR 0068](adr/0068-quanto-posso-gastar-ate-o-proximo-salario.md)) |
| `list_goals`, `get_goal`, `create_goal`, `update_goal`, `archive_goal`, `unarchive_goal`, `add_goal_contribution`, `withdraw_from_goal`, `remove_goal_contribution`, `adjust_reserve_to_balance`, `set_goal_contribution_kind` | Metas, reserva de emergência (`create_goal` com `emergencyReserve`), e guardar/retirar como transferência: mexem no saldo do mês sem virar despesa nem receita ([ADR 0065](adr/0065-reserva-de-emergencia-e-transferencias-nas-metas.md)). A reserva traz o rendimento estimado pelo CDI; `adjust_reserve_to_balance` iguala ao saldo do banco e `set_goal_contribution_kind` marca um depósito como rendimento ([ADR 0066](adr/0066-rendimento-estimado-da-reserva-pelo-cdi.md)) |

Toda ferramenta recebe `profile` (`PERSONAL` ou `COUPLE`). Valores em centavos e meses em `AAAA-MM`. Compra parcelada em
andamento (ex.: 3 de 10): `installmentCount` 10 e `firstInstallmentNumber` 3. As regras são as do app: parcela paga
bloqueia mudar valor, data, parcelas ou cartão e excluir a despesa. Ferramentas que apagam (`delete_*`,
`remove_goal_contribution`) são marcadas como destrutivas para a IA pedir confirmação.

Ficam **de fora, por segurança**: senha, sessões e vínculo da conta do casal. O conector só usa os serviços da API; não altera dados por fora dela.

As ferramentas de lançar recusam compra igual a uma já lançada (mesma descrição, valor, data e pagamento) até o usuário
confirmar (`confirmDuplicates`). O login erra 5 vezes e bloqueia o e-mail por 15 minutos ([ADR 0048](adr/0048-limite-de-tentativas-de-login-no-banco.md)).

O token do conector tem o escopo `mcp`: ele só abre o `/mcp` (qualquer outra rota da API o recusa) e o `/mcp` só aceita
token com esse escopo; o refresh do conector só vale para o cliente OAuth que o recebeu. Duas chamadas iguais ao mesmo
tempo não lançam a mesma compra duas vezes. O `/oauth/register`, o `/oauth/token` e a senha em `/oauth/authorize` têm
limite por IP, e a limpeza semanal apaga códigos vencidos e clientes OAuth sem uso há 30 dias ([ADR 0077](adr/0077-token-do-conector-so-vale-no-mcp.md)).

## Configuração

| Variável | Para quê |
|---|---|
| `MCP_PUBLIC_BASE_URL` | Endereço público da API nos metadados OAuth (padrão: URL do Cloud Run) |
| `MCP_CONSENT_URL` | Tela de autorização da web, ex.: `https://spendly-web-cgr.pages.dev/autorizar`. Vazia: a API mostra a própria página de login. Defina só depois de a web estar publicada (GitHub Variable com o mesmo nome) |

Rotas públicas de login: `/.well-known/oauth-*`, `/oauth/register`, `/oauth/authorize`, `/oauth/token`.
