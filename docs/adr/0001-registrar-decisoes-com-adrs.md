# 0001. Registrar decisões de arquitetura com ADRs

- Status: Aceita
- Data: 2026-12-13

## Contexto

O Spendly é desenvolvido com apoio de agentes de IA e em sessões curtas. Sem um registro
das decisões, o motivo de cada escolha se perde e decisões já tomadas são rediscutidas.

## Decisão

Toda decisão de arquitetura relevante (tecnologia, hospedagem, segurança, contratos,
estrutura do repositório) é registrada como ADR em `docs/adr/`, numerada em sequência,
seguindo o [template](0000-template.md). Um ADR aceito não é editado para mudar de ideia:
cria-se um novo ADR que o substitui e o antigo passa a "Substituída por".

## Consequências

- Agentes e pessoas consultam `docs/adr/` antes de propor mudanças estruturais.
- Mudanças que contrariam um ADR exigem um ADR novo, não só código.
