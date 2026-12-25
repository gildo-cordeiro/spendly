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
  externo) e o `main` lê o valor antes do `runApp`, para o primeiro quadro do Flutter já sair no
  tema certo. O padrão é Automático.
- A janela nativa de abertura do Android usa o fundo do Spendly claro ou escuro conforme o
  sistema (`res/values*/colors.xml`, mesmos valores dos tokens). Quem escolhe Escuro com o sistema
  claro ainda vê um instante de fundo claro, porque o Android abre antes de o app ler a escolha.

## Alternativas consideradas

- Trocar só o `ColorScheme`: menos código, mas as telas já usam tokens de marca que o
  `ColorScheme` não cobre (superfície de destaque lilás, sucesso, alerta).
- Guardar a preferência no `flutter_secure_storage`: sem dependência nova, mas o logout apaga o
  armazenamento todo e a aparência não é segredo.
- Guardar a preferência na conta, pela API: seguiria o usuário entre aparelhos, mas exigiria
  contrato e migração para algo que é do aparelho.

## Consequências

- Cor nova em tela entra na `SpendlyPalette` (com valor claro e escuro), não como token fixo.
- Cores de categoria vêm da API; no escuro, `categoryColor` as clareia só para desenhar.
- A web ganhou o modo escuro (issue #361) com os mesmos tokens: classe `dark` no `<html>`, variáveis do tema
  redefinidas em `.dark` (`apps/web/src/index.css`) e a escolha Automático/Claro/Escuro no cartão
  "Aparência" de Configurações, guardada em `localStorage` (`spendly.theme`). Um script no `index.html`
  aplica a classe antes do primeiro quadro, para não piscar claro. Cor nova na web entra nos dois
  blocos de tokens (`:root` e `.dark`).
  As cores de categoria da web continuam as da API, sem o clareamento que o app faz no escuro.
