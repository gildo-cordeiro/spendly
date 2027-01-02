# Architecture Decision Records (ADRs)

Decisões de arquitetura relevantes do Spendly ficam registradas aqui. Os ADRs nascem ao
longo do projeto, no momento em que a decisão é tomada ou implementada, e não todos de uma vez.

## Quando escrever um ADR

Escreva um ADR quando a decisão:
- escolhe ou troca uma tecnologia, serviço ou provedor;
- muda a estrutura do repositório, os contratos da API ou o modelo de segurança;
- seria difícil ou cara de desfazer;
- vai gerar a pergunta "por que foi feito assim?" daqui a alguns meses.

## Como escrever

1. Copie o [template](0000-template.md) para `NNNN-titulo-curto.md`, com o próximo número livre.
2. Preencha contexto, decisão, alternativas e consequências. Seja breve.
3. Inclua o ADR no mesmo PR da mudança que ele explica e adicione-o ao índice abaixo.
4. ADR aceito não é reescrito: para mudar de ideia, crie um novo que o substitui e marque o
   antigo como "Substituída por".

As decisões já tomadas na especificação e ainda sem ADR estão resumidas em
[docs/architecture.md](../architecture.md); viram ADR quando forem implementadas.

## Índice

| # | Decisão | Status |
|---|---------|--------|
| [0001](0001-registrar-decisoes-com-adrs.md) | Registrar decisões de arquitetura com ADRs | Aceita |
| [0002](0002-monorepo-com-deploys-independentes.md) | Monorepo com deploys independentes por app | Aceita |
| [0003](0003-convencoes-do-contrato-da-api.md) | Padronizar versão, erros, dinheiro e datas no contrato da API | Aceita |
| [0004](0004-cliente-da-api-no-app-mobile.md) | Usar o cliente Dart gerado (dart-dio + built_value) no app mobile | Aceita |
| [0005](0005-cliente-da-api-na-web.md) | Usar o cliente TypeScript gerado, compilado, na web | Aceita |
| [0006](0006-navegacao-do-app-mobile.md) | Usar a NavigationBar do Flutter, sem pacote de rotas, no app mobile | Aceita |
| [0007](0007-rotas-da-web-com-react-router.md) | Usar o React Router no modo data na web | Aceita |
| [0008](0008-tokens-opacos-e-envio-de-email.md) | Guardar tokens opacos só como hash e enviar e-mails depois do commit | Aceita |
| [0009](0009-autenticacao-propria-com-jwt-e-refresh-rotativo.md) | Autenticar na própria API com JWT curto e refresh token rotativo | Aceita |
| [0010](0010-api-em-kotlin-com-gradle.md) | Escrever a API em Kotlin, com Gradle, dentro de apps/ | Aceita |
| [0011](0011-sessao-da-web-com-cookie-e-proxy.md) | Sessão da web com refresh token em cookie HttpOnly e proxy no Cloudflare Pages | Aceita |
| [0012](0012-estado-e-sessao-do-app-mobile.md) | Usar Cubit (flutter_bloc) para estado e DI e guardar a sessão do app no Keystore | Aceita |
| [0013](0013-estilo-da-web-com-tailwind-e-shadcn.md) | Estilizar a web com Tailwind CSS e componentes no padrão shadcn/ui | Aceita |
| [0014](0014-modo-escuro-do-app-mobile.md) | Modo escuro do app com paleta por tema e preferência no aparelho | Aceita |
| [0015](0015-envio-de-email-pelo-brevo.md) | Enviar e-mails pela API transacional do Brevo, com log como alternativa | Aceita |
| [0016](0016-identidade-visual-logo.md) | Logo e ícone do app (S duplo com cifrão) | Aceita |
| [0017](0017-recuperacao-de-senha-por-e-mail.md) | Recuperação de senha por e-mail com token de uso único | Aceita |
| [0018](0018-receitas-por-mes-de-referencia.md) | Registrar receitas por mês de referência com controle opcional | Aceita |
| [0019](0019-pacotes-da-api-por-feature-e-camada.md) | Organizar os pacotes da API por feature e, dentro dela, por camada | Aceita |
| [0020](0020-orcamento-mensal.md) | Orçamento mensal por usuário sobre o total do mês | Substituída em parte pela 0040 |
| [0021](0021-planejamento-50-30-20-por-mes.md) | Planejamento 50/30/20 guardado por mês | Substituída em parte pela 0040 |
| [0022](0022-historico-e-series-mensais.md) | Histórico mensal calculado sob demanda, sem snapshots | Aceita |
| [0023](0023-conta-compartilhada-e-registros-pessoais.md) | Conta compartilhada como dona opcional dos registros | Aceita |
| [0024](0024-lembretes-locais-no-app.md) | Lembretes de despesas como notificações locais agendadas no app | Aceita |
| [0025](0025-convites-da-conta-compartilhada.md) | Convites da conta compartilhada por e-mail com aceite explícito | Aceita |
| [0026](0026-perfil-ativo-no-app.md) | Perfil ativo (Pessoal / Casal) no app e na web | Aceita |
| [0027](0027-identidade-visual-2.md) | Identidade visual 2.0: roxo, Sora e Inter, novo logo | Aceita |
| [0028](0028-mascote-nas-preferencias.md) | Mascote (personagem e cor) guardado nas preferências do usuário | Aceita |
| [0029](0029-humor-financeiro.md) | Humor financeiro (4 estados) calculado na API, por perfil | Aceita |
| [0030](0030-metas-financeiras.md) | Metas financeiras com aportes manuais, por perfil | Aceita |
| [0031](0031-mascotes-em-imagens-3d.md) | Mascotes em imagens 3D recortadas, com cor por ajuste de tom | Aceita |
| [0032](0032-compromissos-do-proximo-mes.md) | Compromissos do próximo mês (parcelas pendentes) no resumo | Aceita |
| [0033](0033-despesas-fixas.md) | Despesas fixas como molde de previsão e total comprometido | Substituída em parte pela 0034 |
| [0034](0034-despesa-fixa-no-formulario.md) | Despesa fixa marcada no formulário, repetida todo mês pela API | Aceita |
| [0035](0035-receitas-com-categoria-e-sempre-ativas.md) | Receitas com categoria (kind) e sempre ativas | Aceita |
| [0036](0036-receita-fixa-no-formulario.md) | Receita fixa marcada no formulário, repetida todo mês pela API | Aceita |
| [0037](0037-botao-unico-e-aba-planejamento.md) | Botão + único de lançamento (app e web) e Planejamento em aba própria | Aceita |
| [0038](0038-fixas-geradas-ao-abrir-o-mes.md) | Fixas geradas ao abrir o mês, sem limite de meses | Aceita |
| [0039](0039-cartoes-e-fatura.md) | Cartões de crédito e data da fatura | Aceita |
| [0040](0040-orcamento-unificado-ao-50-30-20.md) | Orçamento unificado ao 50/30/20, com a renda vinda das receitas | Aceita |
| [0041](0041-entidades-com-id-proprio-persistable.md) | Entidades com id próprio herdam de `UuidEntity` (`Persistable`), sem `SELECT` antes do `INSERT` | Aceita |
| [0042](0042-perfil-ativo-resolvido-em-um-lugar.md) | Perfil ativo resolvido por `@ActiveOwnership`, sem repetir `profile` nos controllers | Aceita |
| [0043](0043-importar-despesas-das-notificacoes.md) | Importar despesas das notificações do banco (Android), via rascunhos para revisar | Aceita |
| [0044](0044-editar-fixa-esta-ou-seguintes.md) | Editar despesa/receita fixa: só esta ou esta e as seguintes | Aceita |
| [0045](0045-mover-despesa-entre-perfis.md) | Mover despesa entre os perfis Pessoal e Casal, mapeando categoria e cartão por nome | Aceita |
| [0046](0046-compra-parcelada-em-andamento.md) | Compra parcelada em andamento (parcela atual) e valor informado da parcela ou do total | Aceita |
| [0047](0047-servidor-mcp-e-login-oauth.md) | Servidor MCP na API e login OAuth próprio, reaproveitando as sessões | Aceita |
| [0048](0048-limite-de-tentativas-de-login-no-banco.md) | Limite de tentativas de login por e-mail, guardado no banco | Aceita |
| [0049](0049-pagar-fatura-do-cartao.md) | Pagar a fatura do cartão de uma vez, marcando as parcelas do mês de vencimento | Aceita |
| [0050](0050-fatura-ao-lado-do-cartao.md) | Fatura em aberto ao lado do cartão, com Pagar e Desfazer, devolvida pela API | Aceita |
| [0051](0051-data-limite-da-despesa-fixa.md) | Data limite opcional (mês) para a despesa fixa parar de repetir | Aceita |
| [0052](0052-despesa-fixa-no-cartao.md) | Despesa fixa aceita cartão de crédito e cada mês cai na fatura certa | Aceita |
| [0053](0053-avisos-do-casal-por-fcm.md) | Avisos do casal no celular pelo FCM, com preferências por usuário | Aceita |
| [0055](0055-limite-mensal-por-categoria.md) | Limite mensal opcional por categoria, com aviso em 80% e ao estourar | Aceita |
| [0054](0054-previsao-de-saldo-do-fim-do-mes.md) | Previsão de saldo do fim do mês calculada na API a partir do que já está lançado | Aceita |
| [0056](0056-comparativo-por-categoria.md) | Comparativo de gastos por categoria com o mês anterior, calculado na API | Aceita |
| [0057](0057-acerto-de-contas-do-casal.md) | Acerto de contas do casal: quem pagou, divisão configurável por mês e acertos registrados | Aceita |
| [0061](0061-lancamento-rapido-pela-tela-inicial.md) | Lançamento rápido por widget e atalhos na tela inicial do celular | Aceita |
| [0060](0060-trava-do-app-por-biometria-ou-pin.md) | Trava opcional do app mobile pela biometria ou PIN do celular | Aceita |
| [0062](0062-parcelas-por-mes.md) | Parcelas por mês: agenda de vencimentos e fim de cada compra parcelada, calculada na API | Aceita |
| [0063](0063-parcelas-por-mes-por-cartao.md) | Parcelas por mês: visão unificada e por cartão, com os totais por cartão vindos da API | Aceita |
| [0064](0064-graficos-do-dashboard-com-recharts.md) | Gráficos do dashboard da web com Recharts, cores coral e verde e colunas na mesma altura | Aceita |
| [0065](0065-reserva-de-emergencia-e-transferencias-nas-metas.md) | Guardar e retirar das metas viram transferências e a meta pode ser a reserva de emergência | Aceita |
| [0066](0066-rendimento-estimado-da-reserva-pelo-cdi.md) | Rendimento estimado da reserva pelo CDI do Banco Central e ajuste ao saldo real | Aceita |
| [0067](0067-lancamento-mensal-do-rendimento-da-reserva.md) | Lançamento mensal automático do rendimento da reserva, com aviso e conferência com o banco | Aceita |
| [0068](0068-quanto-posso-gastar-ate-o-proximo-salario.md) | Saldo livre até o próximo salário, com saldo da conta calculado a partir de um ponto de partida | Aceita |
| [0069](0069-compromissos-do-proximo-mes-fora-do-dashboard.md) | Compromissos do próximo mês saem do dashboard da web e vão para a página Compromissos | Aceita |
| [0070](0070-despesa-ja-paga-ao-lancar.md) | Despesa lançada já paga (Pix, débito e dinheiro à vista) | Aceita |
| [0071](0071-meus-dados-e-configuracoes-em-abas.md) | Meus dados (nome e senha) e Configurações organizadas por tema na web e no app | Aceita |
| [0072](0072-total-dos-itens-filtrados-e-selecionados-na-planilha.md) | Total dos itens filtrados e selecionados na planilha da web (soma só dos valores exibidos) | Aceita |
| [0073](0073-subtotal-das-categorias-escondidas-no-dashboard.md) | Subtotal das categorias escondidas no dashboard da web (soma só dos valores exibidos) | Aceita |
| [0074](0074-backup-diario-do-banco-criptografado.md) | Backup diário do banco no GitHub Actions, criptografado com age, retenção de 30 dias | Aceita |
| [0075](0075-limite-de-tentativas-por-ip-e-limpeza-de-sessoes.md) | Limite de tentativas por IP em login, cadastro e e-mails; limpeza semanal de sessões vencidas | Aceita |
| [0076](0076-secrets-da-api-no-secret-manager.md) | Secrets da API (senha do banco, JWT, Brevo, proxy) no Secret Manager, com fallback para o GitHub Secrets | Aceita |
| [0077](0077-token-do-conector-so-vale-no-mcp.md) | Token do conector só vale no MCP; refresh preso ao cliente OAuth; limite por IP e limpeza do login OAuth | Aceita |
| [0078](0078-aviso-de-fixa-repetida-na-importacao.md) | Aviso de despesa fixa repetida na importação do banco (app) | Aceita |
| [0079](0079-componentes-oficiais-do-shadcn-na-web.md) | Web usa os componentes oficiais do shadcn/ui (instalados pelo CLI) e o Spendly os compõe | Aceita |
| [0080](0080-tela-fatura-do-cartao.md) | Tela Fatura do cartão: ver e trocar de fatura por mês e cartão | Aceita |
| [0081](0081-ordenar-compras-da-fatura.md) | Ordenar as compras da Fatura; abre pela data de lançamento | Aceita |
| [0082](0082-previsao-do-mes-por-periodos-de-salario.md) | Previsão do mês no app: saldo e períodos de salário, com atrasado | Aceita |
