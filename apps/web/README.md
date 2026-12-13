# Spendly Web

React + TypeScript (Vite). Hospedado no Cloudflare Pages.

```bash
npm ci
npm run dev
npm run lint && npm run typecheck && npm test && npm run build
```

- Tokens de design: `src/index.css` (espelham `apps/mobile/lib/app/theme/spendly_colors.dart`).
- URL da API: `VITE_API_BASE_URL` (definida no build).
- `public/_redirects` mantém o roteamento no cliente.
- Regras financeiras ficam na API; aqui só exibição e validação de formato.
