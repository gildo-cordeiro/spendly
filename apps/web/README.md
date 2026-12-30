# Spendly Web

React + TypeScript (Vite). Hospedado no Cloudflare Pages.

```bash
npm ci
npm run dev
npm run lint && npm run typecheck && npm test && npm run build
```

- Tokens de design: `src/index.css` (espelham `apps/mobile/lib/app/theme/spendly_colors.dart`), usados como classes do Tailwind. Componentes oficiais do shadcn/ui em `src/components/ui` (instalados pelo CLI, ADR 0078); os componentes do Spendly, que os compõem, ficam em `src/components/app`.
- API na mesma origem: `/v1/*` vai para a API pelo proxy do Vite (dev) ou pela Pages Function
  em `functions/` (produção). Sessão e tokens: ADR 0011.
- `public/_redirects` mantém o roteamento no cliente.
- Regras financeiras ficam na API; aqui só exibição e validação de formato.
