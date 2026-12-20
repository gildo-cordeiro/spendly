# 0028. Mascote guardado nas preferências do usuário

- Status: aceito
- Data: 2026-12-20

## Contexto

A identidade 2.0 ([ADR 0027](0027-identidade-visual-2.md), do PR #149) traz os mascotes Penny e Max. Cada usuário escolhe o personagem e a cor
da pelagem, e a escolha precisa valer no app e na web (issue #136).

## Decisão

- A escolha fica na tabela `users` (`mascot_character`, `mascot_color`), nula até a primeira
  escolha. Uma restrição exige os dois campos juntos e só aceita `PENNY` ou `MAX` e as seis cores
  oficiais (`#7058C8`, `#A99AE8`, `#5487CC`, `#70C6A5`, `#F4C56E`, `#EF858C`).
- Entra em `/v1/account/preferences`. O `PUT` passou a alterar só os campos enviados
  (`incomeTrackingEnabled` e `mascot`), exigindo ao menos um; clientes antigos, que mandam só
  `incomeTrackingEnabled`, continuam funcionando.
- A cor chega como HEX; a API valida contra a lista oficial (o enum `MascotColor` é o lugar de
  acrescentar novas cores ou personagens, com migração que atualiza as restrições).
- A escolha não afeta dados financeiros nem permissões.

## Consequências

- Todas as combinações de personagem e cor são válidas.
- O mascote do parceiro, para a exibição conjunta no perfil Casal, será exposto na issue #140.
