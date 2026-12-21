# 0020. Orçamento mensal por usuário sobre o total do mês

- Status: substituída em parte pela [0040](0040-orcamento-unificado-ao-50-30-20.md)
- Data: 2026-12-20

## Contexto

O resumo mensal precisa mostrar orçamento, saldo disponível e percentual usado (#33), com opção de repetir o mês
anterior.

## Decisão

- Um orçamento por usuário e mês (`budgets`, valor em centavos, único por usuário e mês), em `/v1/budgets/{mês}`.
  O `PUT` faz upsert no banco, então chamadas simultâneas não geram conflito.
- `POST /v1/budgets/{mês}/repeat-previous` copia o orçamento mais recente de um mês anterior (não só o imediato),
  para o orçamento valer mesmo depois de meses sem configuração. Sem anterior, responde `NO_PREVIOUS_BUDGET`.
- O resumo traz `budget` (`amountCents`, `balanceCents`, `usedBasisPoints`), nulo quando o mês não tem orçamento.
  O gasto é o total das parcelas do mês, pessoais e compartilhadas, dentro do perfil ativo;
  o saldo é `orçamento - gasto` (negativo se estourou) e o percentual usado pode passar de 10000 pontos-base.

## Alternativas consideradas

- Orçamento que vale a partir de um mês até mudar: esconde o valor do mês e dificulta o histórico.
- Gasto do orçamento respeitando um filtro de recorte: o mesmo orçamento mostraria saldos diferentes por tela.

## Consequências

Cada mês novo precisa de orçamento próprio (ou de repetir o anterior). Parcelas futuras só pesam no mês em que
vencem. O 50/30/20 (#34) usa a renda, não este orçamento.
