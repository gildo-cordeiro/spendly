# 0013. Estilizar a web com Tailwind CSS e componentes no padrão shadcn/ui

- Status: Aceita
- Data: 2026-12-19

## Contexto

A web usava CSS Modules com tokens em `src/index.css`. O resultado ficou funcional, mas o Gildo
achou o visual datado e pediu algo moderno e fluido, com a mesma paleta, usando shadcn/ui
(issue #93). A web precisa continuar sem serviço pago, acessível e com os tokens da marca como
fonte única das cores.

## Decisão

- Tailwind CSS v4 (plugin `@tailwindcss/vite`) para estilo, com os tokens da marca em
  `src/index.css` no formato de tema do shadcn/ui (`--primary`, `--secondary`, `--accent`,
  `--muted`, `--destructive`, ...) expostos ao Tailwind por `@theme inline`. Classes usam esses
  nomes (`bg-primary`, `text-muted-foreground`); hex só em `index.css`.
- Componentes em `src/components/ui` seguem o padrão do shadcn/ui: código no repositório,
  variantes com `class-variance-authority` e composição de classes com `cn` (`clsx` +
  `tailwind-merge`). A API pública dos componentes (Button, Card, TextInput, Select, Table...)
  foi mantida. Primitivos do Radix entram quando um componente precisar (diálogo, menu
  suspenso), não antes.
- Ícones com `lucide-react`; animações com `tw-animate-css`; fonte Inter servida pelo próprio
  bundle (`@fontsource-variable/inter`), sem CDN externo.
- Movimento sempre desligável: `prefers-reduced-motion` zera animações e transições.

## Alternativas consideradas

- Manter CSS Modules e só refinar: não atende ao pedido de usar shadcn/ui.
- Rodar a CLI do shadcn: ela baixa os componentes de um servidor externo; escrevemos os
  componentes à mão no mesmo padrão, ajustados à paleta e aos testes existentes.
- Biblioteca de componentes pronta (MUI, Chakra): mais peso e tema mais difícil de alinhar à marca.

## Consequências

- O `Select` usa `@radix-ui/react-select` (lista no estilo shadcn, issue #280), mantendo `label`, `options`, `value` e `onChange(event.target.value)`. Em diálogos nativos (`<dialog>`), a lista abre dentro do próprio diálogo.
- Sem CSS Modules na web; estilos ficam nas classes dos componentes.
- Cores novas viram token em `src/index.css` antes de serem usadas.
- (Paleta substituída pelo ADR 0027.) A paleta da marca (azul `#5275D8`, lilás `#A995E8`, navy `#202A44`, lilás claro `#F1EEFA`,
  fundo `#F5F7FB`) não mudou. Ajustes só da web, por contraste ou estados de interface: cinza
  secundário `#646D84` (era `#727B91`, abaixo de 4,5:1 em texto pequeno), azul forte `#3D5FC2`
  para texto em azul e hover, e tons claros de sucesso, aviso e erro. O app mobile não muda
  neste PR; alinhar o cinza lá fica para um PR próprio, se fizer sentido.
- O bundle ganhou a fonte Inter (woff2 por subconjunto) e os ícones usados do lucide.
