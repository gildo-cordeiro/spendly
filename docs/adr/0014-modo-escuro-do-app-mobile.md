# 0014. Modo escuro do app com paleta por tema e preferência no aparelho

- Status: Aceita
- Data: 2026-12-20

## Contexto

O Gildo pediu a opção de modo escuro no app (issue #101). Até aqui as telas usavam direto os
tokens de `SpendlyColors`, que são as cores do modo claro, então trocar só o `ThemeData` não
bastaria: textos secundários, bordas e superfícies continuariam claros.

## Decisão

- **Tokens do modo escuro** em `SpendlyDarkColors` (`lib/app/theme/spendly_colors.dart`): a marca
  clareada para manter contraste AA sobre fundo escuro (texto, primária, sucesso, alerta e perigo
  com 6,7:1 ou mais sobre a superfície).
- **`SpendlyPalette`**, um `ThemeExtension` com nomes semânticos (`primary`, `onPrimary`,
  `accentSurface`, `onAccentSurface`, `surface`, `textSecondary`, `border`, `success`...). Há uma
  paleta clara e uma escura, e `SpendlyTheme.light()`/`dark()` saem da mesma função a partir dela.
  Widgets usam `context.palette`; `SpendlyColors` fica para o tema e para valores fixos de marca.
- **Aparência escolhida pelo usuário**: Automático (segue o sistema), Claro ou Escuro, na folha
  da conta. A `ThemeModeCubit` guarda a escolha com `shared_preferences` (gratuito, sem serviço
  externo) e o `main` lê o valor antes do `runApp`, para o app não abrir piscando no tema errado.
  O padrão é Automático.

## Alternativas consideradas

- Trocar só o `ColorScheme`: menos código, mas as telas já usam tokens de marca que o
  `ColorScheme` não cobre (superfície de destaque lilás, sucesso, alerta).
- Guardar a preferência no `flutter_secure_storage`: sem dependência nova, mas o logout apaga o
  armazenamento todo e a aparência não é segredo.
- Guardar a preferência na conta, pela API: seguiria o usuário entre aparelhos, mas exigiria
  contrato e migração para algo que é do aparelho.

## Consequências

- Cor nova em tela entra na `SpendlyPalette` (com valor claro e escuro), não como token fixo.
- Cores de categoria vêm da API e são as mesmas nos dois temas.
- A web não tem modo escuro; se ganhar, os tokens escuros devem ser os mesmos.
