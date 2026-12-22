# 0048. Limite de tentativas de login guardado no banco

- Status: aceito
- Data: 2026-12-22
- Complementa: [0009](0009-autenticacao-propria-com-jwt-e-refresh-rotativo.md), [0047](0047-servidor-mcp-e-login-oauth.md)

## Contexto

O login (`/v1/auth/login` e a tela de login do conector MCP) aceitava tentativas de senha sem limite. A API roda em
várias instâncias do Cloud Run, então um contador em memória não vale.

## Decisão

- `LoginThrottle` guarda em `login_attempts` (V27) as falhas por e-mail: 5 falhas em 15 minutos bloqueiam o e-mail por
  15 minutos, com `429 TOO_MANY_LOGIN_ATTEMPTS`. Durante o bloqueio nem a senha certa entra. Login certo zera a contagem.
- Conta também e-mail que não existe, e a resposta é igual, para não revelar quem tem conta. Linhas antigas são apagadas
  a cada falha.
- Vale para `AuthenticationService.verifyCredentials`, usado pelo login e pelo OAuth do MCP.
- No MCP, `create_expense` e `create_expenses` recusam compra igual (mesma descrição, valor, data e forma de pagamento) a
  uma já lançada ou repetida no pedido, e a IA só repete com `confirmDuplicates=true` depois de perguntar ao usuário.

## Consequências

- Quem erra a senha 5 vezes fica 15 minutos sem entrar, e alguém que saiba o e-mail pode bloquear a conta de propósito.
  Limite por IP fica para depois, porque o IP vem de cabeçalho do Cloud Run.
- Cada tentativa errada faz escritas no banco, que é o do plano gratuito.
- Duas compras iguais de verdade no mesmo dia exigem a confirmação do usuário.
