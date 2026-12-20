# 0018. Registrar receitas por mês de referência com controle opcional

- Status: Aceita
- Data: 2026-12-20

## Contexto

O planejamento (Fase 3) precisa da renda do mês para calcular orçamento, saldo e o 50/30/20. Nem todo usuário quer
controlar receitas, então o resumo mensal não pode exigi-las.

## Decisão

- Receitas ficam em `incomes`, por usuário, com valor em centavos, data em que entrou e **mês de referência**
  (primeiro dia do mês no banco, `YearMonth` na API). Sem mês informado, vale o mês da data; assim um salário pago
  em 29/11 pode pertencer a dezembro.
- A preferência `incomeTrackingEnabled` fica no usuário (`/v1/account/preferences`, padrão desligada). Os endpoints
  de receitas funcionam sempre; só o resumo mensal muda: `incomeCents` vem preenchido quando a preferência está
  ligada e `null` quando desligada.
- A soma das receitas do mês é calculada na API.
- Exclusão é física, como nas despesas; o histórico de alterações entra com a auditoria (#44).

## Alternativas consideradas

- Mês de referência derivado só da data: não cobre salário antecipado ou pago em outro mês.
- Soft delete agora: incoerente com despesas; a auditoria da #44 cobre as duas de uma vez.

## Consequências

Os clientes precisam tratar `incomeCents` nulo. O saldo disponível do resumo (`availableBalanceCents`, #161) é a receita do mês menos o total de despesas do mês, sem acumular meses anteriores, e também é nulo com o controle desligado. Orçamento (#33) e 50/30/20 (#34) usam esta soma como renda do mês.
