# 0031. Mascotes em imagens 3D recortadas, com cor por ajuste de tom

- Status: aceito
- Data: 2026-12-20

## Contexto

O Gildo rejeitou a versão vetorial dos mascotes por não ser fiel à referência 3D e escolheu usar as
imagens 3D de Penny e Max (issue #141). As imagens chegam geradas fora do repositório, em PNG com
transparência ou em pranchas com várias poses.

## Decisão

- Os mascotes são imagens raster (WebP com alfa), uma por pose, personagem e cor oficial
  (`purple`, `lilac`, `blue`, `mint`, `soft-yellow`, `coral`). Poses do casal ficam nas cores originais.
- A troca de cor é um ajuste de tom na pelagem, feita pelo script `packages/mascots-3d/build.py`;
  os apps só carregam o arquivo pronto (`apps/web/public/mascots`, `apps/mobile/assets/mascots`).
- As origens (PNG) ficam fora do repositório. `cutout_sheet.py` recorta poses de pranchas como
  solução provisória; ao chegarem poses isoladas em alta, basta regerar com `build.py`.
- O humor financeiro escolhe a pose: `VERY_HAPPY` usa `comemorando`, `CALM` usa `tranquilo`,
  `WORRIED` usa `preocupado` e `SAD` usa `triste`. `feliz` serve à escolha do mascote. Poses de apoio (#159): `moeda` no topo das metas, `acenando` nas boas-vindas e na lista de metas vazia; no casal, `meta` e `planejando`. O convite "Escolha seu companheiro Spendly!" aparece no Resumo enquanto a pessoa não escolheu o mascote.
- Animação: leve, no mascote inteiro (respirar e balançar), desligada com `prefers-reduced-motion`
  e com a configuração de acessibilidade do sistema. Partes (olhos, rabo) ficam para quando houver
  camadas.

## Consequências

- Cerca de 1,3 MB de imagens em cada app; poses novas aumentam esse total.
- O recorte provisório das pranchas tem bordas e vãos imperfeitos, e a cor do Max deixa
  alguns fios escuros no rabo; resolve com as poses em alta resolução (já trocadas para a maioria; falta `penny-preocupado`).
- Trocar de personagem ou de cor não exige nova versão da API: a escolha já está nas preferências
  ([ADR 0028](0028-mascote-nas-preferencias.md)).
