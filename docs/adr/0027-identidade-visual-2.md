# 0027. Identidade visual 2.0: roxo, Sora e Inter, novo logo

- Status: aceito
- Data: 2026-12-20

## Contexto

O documento "Upgrade" (identidade 2.0) troca a cor principal de azul para roxo, define Sora para
títulos e Inter para a interface, e traz um novo logo. O Gildo confirmou a troca da interface e do
logo (issue #135) e escolheu o `logo.jpg` do Drive como logo oficial. Isto substitui o
[ADR 0016](0016-identidade-visual-logo.md).

## Decisão

- Tokens: roxo `#7058C8` (principal), lilás `#A99AE8`, azul `#5487CC`, navy `#20243A` (texto),
  lavanda `#E9E5F8` (fundos secundários) e fundo `#F5F6FA`. Web (`index.css`) e app
  (`spendly_colors.dart`) seguem em sincronia. O modo escuro do app ganhou uma versão clareada
  do roxo (`#B3A5F0`) e fundos arroxeados, mantendo contraste AA.
- Cores de estado (sucesso, aviso, erro) seguem as tonalidades escuras já ajustadas para texto
  AA. O verde menta `#70C6A5`, o amarelo `#F4C56E` e o coral `#EF858C` do doc ficam para
  preenchimentos, gráficos e o humor dos mascotes, nunca para texto sobre branco. O azul
  `#5487CC` tem 3,7:1 sobre branco: só para elementos gráficos, não para texto.
- Tipografia: Sora (títulos e logotipo) e Inter (restante), ambas empacotadas, sem CDN:
  `@fontsource-variable/sora` e `inter` na web; TTFs variáveis (licença OFL, copiada ao lado)
  em `apps/mobile/assets/fonts`.
- Logo: o S em fita com degradê roxo, azul e turquesa é a marca; a interface usa o roxo do doc, e
  o degradê fica só no logo. A grafia do nome na marca é `spendly`, em minúsculas (textos corridos
  continuam "Spendly"). Os arquivos foram tratados a partir do JPG (4x, sem ruído, fundo
  transparente). Na web, `public/brand/logo-s.png`, favicon e apple-touch-icon; no app,
  `assets/brand/logo_s.png`, ícone legado e primeiro plano do ícone adaptativo.
- O fundo do ícone adaptativo do Android está provisoriamente branco, até o Gildo escolher entre
  branco e lavanda.

## Consequências

- O logo é raster (não há vetor original); o favicon usa PNG/ICO. Se o Gildo tiver o vetor,
  trocar os arquivos sem mexer no código.
- O degradê perde detalhe em tamanhos muito pequenos; o favicon usa o mesmo desenho.
- `index.html` leva `theme-color` com o hex do roxo (HTML estático não lê token): manter em sincronia com `--brand-purple`.
- Cores de categoria (dados do usuário) não mudam.
- A versão horizontal do logo (símbolo + "spendly") é o `BrandMark`, composto em código.
