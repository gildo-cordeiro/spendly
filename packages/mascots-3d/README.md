# Mascotes 3D (Penny e Max)

Pipeline das imagens dos mascotes da identidade 2.0 (issue #141). Os arquivos de origem
(PNG com transparência) ficam fora do repositório, na pasta compartilhada do projeto; aqui entram só
os scripts e, nos apps, as poses geradas em WebP.

- `cutout_sheet.py`: recorta as poses de uma prancha com xadrez desenhado no fundo. Resultado
  **provisório**: bordas e pequenos vãos entre rabo e corpo ainda saem imperfeitos.
- `remove_white_background.py`: tira o fundo branco liso de uma pose (JPEG ou PNG) e salva PNG com
  alfa; mantém o vão branco entre os gatos do casal como transparente e o pelo branco como pelo.
- `build.py`: lê as pastas de origem e gera, para Penny e Max, uma versão por cor oficial
  (`purple`, `lilac`, `blue`, `mint`, `soft-yellow`, `coral`) em `<saida>/<personagem>/<cor>/<pose>.webp`.
  As poses do casal (`casal-*`) saem em `<saida>/casal/<pose>.webp`, nas cores originais.
  A troca de cor muda o tom da pelagem; olhos e coleira ficam como estão.

```
python build.py --sources poses-provisorias/ poses-alta/ --out dist/
```

Pastas dadas depois sobrescrevem as anteriores: ao chegar uma pose em alta resolução
(`penny-feliz.png`, `max-triste.png`...), basta pô-la em `poses-alta/` e gerar de novo.

Poses usadas nos apps: `feliz`, `tranquilo`, `preocupado`, `triste` (humores), `comemorando`, `moeda` e `acenando` (metas, telas vazias e boas-vindas); do casal, `feliz`, `tranquilo`, `preocupado`, `comemorando`, `meta` e `planejando`.
Cor original: Penny `lilac`, Max `blue`. Limite de 320 px no maior lado; a imagem é recortada pela área visível antes de redimensionar.

Situação atual: todas as poses vêm das imagens em alta resolução, exceto `penny-preocupado`, `moeda`
e as extras, que ainda são recortes provisórios das pranchas.
