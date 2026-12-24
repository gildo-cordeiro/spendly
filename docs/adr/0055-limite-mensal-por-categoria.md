# 0055. Limite mensal por categoria com aviso

- Status: aceito
- Data: 2026-12-24
- Complementa: [0053](0053-avisos-do-casal-por-fcm.md), [0021](0021-planejamento-50-30-20-por-mes.md)

## Contexto

O Planejamento controla só os três grupos 50/30/20. Não havia como dizer "Mercado não passa de R$ 1.000" nem ser
avisado antes de estourar. A issue #332 pede esse limite por categoria. O Gildo aprovou o desenho em 2026-12-24.

## Decisão

- **Limite opcional por categoria de despesa** (V34, `categories.monthly_limit_cents`, em centavos, maior que zero).
  Categoria de receita ignora o campo. O limite vale para o perfil dono da categoria (Pessoal ou Casal).
- **Uso calculado na API** (regra 3): `GET /v1/categories/spending` devolve `limit` com `limitCents`,
  `usedBasisPoints`, `remainingCents` e `status` (`ON_TRACK`, `NEAR_LIMIT` a partir de 80%, `EXCEEDED` acima do limite), sobre as parcelas
  que vencem no mês, como o resto do gasto. Categoria com limite e sem gasto aparece com total zero. Os clientes só exibem.
- **Aviso por FCM** em duas marcas por categoria e mês: 80% e ao estourar. `category_limit_alerts` (V34) guarda o que já foi
  avisado, então cada marca avisa uma vez no mês; se um lançamento cruza as duas de uma vez, vai só o aviso de estouro.
  Reduzir o gasto depois não "reabre" o aviso no mesmo mês.
- **Quando verifica:** depois do commit de criar, editar ou mover uma despesa, no mês atual (fuso America/Fortaleza),
  dentro da requisição, como no ADR 0053. Falha no envio nunca desfaz o lançamento.
- **Quem recebe:** o dono da categoria no perfil Pessoal; os dois no Casal (inclusive quem lançou, porque o limite é de
  todos). Preferência própria `couple_alert_settings.category_limits` (V34, padrão ligado), independente do liga/desliga
  dos avisos do casal e do "mostrar o valor", que também vale aqui.
- **Editar o limite:** `PUT /v1/categories/{id}` com `monthlyLimitCents` ausente mantém o limite atual (cliente antigo
  não apaga sem querer) e `0` remove. Mudar o limite apaga o que já foi avisado da categoria e confere o gasto na hora,
  então um limite novo volta a avisar.
- **Envio fora da transação:** o registro do aviso (`category_limit_alerts`) fecha numa transação curta; os pushes saem
  depois dela, sem segurar conexão do banco.
- **Fora do escopo:** fixas geradas em lote, mover despesas ao excluir uma categoria e o pagamento de parcela não disparam a verificação; a próxima despesa lançada
  na categoria avisa. Limite não bloqueia lançamento.
- **MCP:** `create_category` e `update_category` aceitam `monthlyLimitCents` (em `update_category`, 0 remove o limite).
- **Custo:** nada novo; usa o FCM do ADR 0053. Orçamento zero preservado.

## Consequências

- O envio compartilha o `PushDelivery`, extraído do dispatcher do ADR 0053.
- `PUT /v1/account/couple-alerts` ganha `categoryLimits`; sem ele no corpo (app antigo), o valor atual é mantido.
