# 0009. Autenticar na própria API com JWT curto e refresh token rotativo

- Status: Aceita
- Data: 2026-12-13

## Contexto

Mobile e web precisam de login com sessão longa por dispositivo, e o orçamento é zero: nada de
provedor de identidade pago. A API roda no Cloud Run escalando a zero, com um banco gratuito de
poucas conexões, então validar cada requisição no banco custa caro. A spec (seção 6.7) já fixou
a direção; este ADR registra como ela foi implementada na issue #17.

## Decisão

- **Spring Security como resource server**, com chave simétrica HS256 vinda do secret
  `JWT_SECRET` (Base64, mínimo de 32 bytes; a API não sobe sem ela em produção).
- **Access token JWT de 15 minutos**, validado só pela assinatura, emissor (`spendly-api`) e
  validade, sem consulta ao banco. Claims: `sub` (id do usuário) e `sid` (id da sessão).
- **Refresh token opaco**, no formato do ADR 0008 (só o SHA-256 no banco), válido por 30 dias e
  trocado a cada uso. Cada login abre uma sessão (`auth_sessions`) por dispositivo; os refresh
  tokens (`refresh_tokens`) pertencem a ela.
- **Reuso de refresh já trocado revoga a sessão inteira** (detecção de roubo). O refresh trava a
  sessão (`SELECT ... FOR UPDATE`), então dois refreshes simultâneos do mesmo token também contam
  como reuso.
- Logout e `DELETE /v1/auth/sessions/{id}` revogam a sessão. O access token dela continua válido
  até vencer, no máximo 15 minutos: é o custo de não consultar o banco.
- Login com e-mail ou senha errados responde sempre `INVALID_CREDENTIALS`, com uma verificação
  BCrypt mesmo quando o e-mail não existe, para não revelar contas pelo tempo de resposta.
- **Conta com e-mail não verificado pode logar por enquanto.** Sem o envio real de e-mail (#15),
  ninguém conseguiria verificar em produção. A resposta traz `user.emailVerified`; quando o Brevo
  entrar, revemos se o login passa a exigir verificação.

## Alternativas consideradas

- Supabase Auth, Firebase Auth ou outro provedor: acopla a identidade a um serviço externo e aos
  limites do plano gratuito; a spec pediu autenticação própria.
- Só access tokens longos: logout e revogação por dispositivo ficariam impossíveis sem banco.
- RS256 com par de chaves: útil quando outro serviço valida os tokens; aqui só a própria API
  valida, e um segredo simétrico é mais simples de cadastrar e girar.
- Sessão com cookie: a web e o app consomem a mesma API por header `Authorization`, e o CORS já
  está configurado sem credenciais.

## Consequências

- Trocar o `JWT_SECRET` invalida todos os access tokens; os apps se recuperam pelo refresh.
- Os apps guardam o refresh token em armazenamento seguro e renovam o access token ao receber 401.
  O refresh precisa ser serializado no cliente (um por vez e, na web, um só entre abas): repetir
  um refresh com o token antigo, por exemplo depois de uma resposta perdida, encerra a sessão.
- As rotas públicas de auth ignoram o header `Authorization`, então um access vencido enviado
  por um interceptor global não atrapalha o refresh.
- Cada refresh grava uma linha em `refresh_tokens`; a limpeza de tokens vencidos fica para uma
  issue própria.
- Falta limite de tentativas por IP em login, cadastro e reenvio; fica para uma issue própria,
  antes de ligar o Brevo.
