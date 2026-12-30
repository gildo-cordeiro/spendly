# 0078. Web com os componentes oficiais do shadcn/ui

- Status: Aceita
- Data: 2026-12-30
- Complementa: [0013](0013-estilo-da-web-com-tailwind-e-shadcn.md)

## Contexto

A ADR 0013 adotou o padrão do shadcn/ui, mas os componentes foram escritos à mão porque o CLI não
rodava no ambiente da época. O Gildo pediu os componentes originais ("use o shadcn original").

## Decisão

- `apps/web/components.json` configura o CLI (`npx shadcn@latest add <componente>`). Em
  `src/components/ui` ficam só os arquivos oficiais (button, card, input, textarea, label, switch,
  select, dialog, alert, table), com a pasta `radix-ui` como base de acessibilidade (teclado, foco,
  `aria-*`). Alias `@/` aponta para `src`; `cn` fica em `src/lib/utils.ts`.
- Os componentes do Spendly (`Button` com `loading`, `Select` por opções, `DetailsModal`, `Field`,
  `Table` em cartões no celular...) ficam em `src/components/app` e compõem os oficiais. A API
  usada pelas telas foi mantida, então as telas não mudaram.
- `DetailsModal` usa o `Dialog` do shadcn (Radix) no lugar do `<dialog>` nativo: no celular continua
  como folha inferior, e o foco volta a quem abriu. O `Select` usa o `Select` do shadcn, e o
  `Switch` virou o `Switch` do Radix (`role="switch"` com `aria-checked`).
- Token `--accent` agora é o fundo suave de hover do shadcn; o lilás da marca passou para
  `--lilac` (`bg-lilac`, `from-lilac`...). Entraram também `--popover` e `--accent-foreground`.

## Consequências

- Atualizar um componente é rodar o CLI de novo, sem retrabalho manual.
- O conteúdo dos modais sai do DOM do cartão e vai para um portal no `body`; testes procuram o
  diálogo com `screen.findByRole('dialog')`.
- Dependência nova: `radix-ui`; `@radix-ui/react-select` saiu.
