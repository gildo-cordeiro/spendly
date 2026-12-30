# Deploy e CI/CD

Cada app tem seu próprio workflow em `.github/workflows/`, disparado só quando a sua pasta
muda. PRs rodam só a validação; o deploy acontece em `push` na `main` ou ao rodar o
workflow manualmente (**Actions → Run workflow**) na `main`. Depois de cadastrar ou mudar
`API_BASE_URL`, rode o `web.yml` manualmente para gerar a web com a nova URL.

| Workflow | Dispara com mudanças em | Valida | Entrega |
|---|---|---|---|
| `api.yml` | `apps/api/**`, `packages/api-contracts/**` | `gradlew build` + contrato OpenAPI atualizado | Imagem no Artifact Registry e deploy no Cloud Run |
| `web.yml` | `apps/web/**` | lint, typecheck, testes, build | Deploy no Cloudflare Pages (site e proxy `/v1` em `functions/`; `API_ORIGIN` vem de `API_BASE_URL` e vai para o `wrangler.toml` no deploy, não pelo painel) |
| `mobile.yml` | `apps/mobile/**` | analyze, formatação, testes | APK assinado com a chave fixa, como artefato do workflow, só após o merge na `main` (o PR roda só formatação, analyze e testes) |
| `supabase-keepalive.yml` | agenda (a cada 3 dias) ou manual | — | `GET /health` da API |
| `backup-banco.yml` | agenda (diária) ou manual | — | Backup criptografado do banco como artifact por 30 dias (ver [backup.md](backup.md)) |
| `reserve-yield.yml` | agenda (dias 3 a 10, 09:30 em Fortaleza) ou manual | — | `POST /internal/jobs/reserve-yield` da API, que lança o rendimento do mês anterior nas reservas. Sem segredo: a API valida o token OIDC que o GitHub Actions emite para este workflow na `main` |
| `cleanup-sessions.yml` | agenda (domingo, 04:00 em Fortaleza) ou manual | — | `POST /internal/jobs/cleanup-sessions` da API, que apaga refresh tokens vencidos há mais de 7 dias, as sessões que ficaram sem token, contadores de login antigos, códigos de autorização do conector vencidos e clientes OAuth sem uso há 30 dias. Sem segredo: mesmo token OIDC do `reserve-yield.yml`, mas a API só aceita o workflow certo para cada tarefa |

O build da imagem da API usa Buildx com cache de camadas no GitHub Actions (gratuito), então as
dependências do Gradle só são baixadas de novo quando os arquivos de build mudam. Se o download
ainda falhar (limite 429 do Maven Central), o deploy espera 1 minuto e tenta mais uma vez.

Os jobs de deploy verificam se a configuração existe. Enquanto ela não for cadastrada,
eles são pulados com um aviso, sem falhar o workflow.

## Configuração no GitHub

Em **Settings → Secrets and variables → Actions**.

### Variables (não sensíveis)

| Nome | Exemplo | Uso |
|---|---|---|
| `GCP_PROJECT_ID` | `spendly-123456` | Projeto do Google Cloud |
| `GCP_REGION` | `southamerica-east1` | Região do Cloud Run e do Artifact Registry |
| `API_BASE_URL` | `https://spendly-api-xxxx.a.run.app` | Keep-alive, destino do proxy `/v1` da web (ADR 0011) e build do APK (obrigatória para o APK e o deploy da web) |
| `CLOUDFLARE_PAGES_PROJECT` | `spendly-web` | Projeto no Cloudflare Pages |
| `CORS_ALLOWED_ORIGINS` | `https://spendly-web.pages.dev` | Origens da web aceitas pela API (o proxy repassa o `Origin` do navegador), separadas por **espaço** (o deploy do Cloud Run separa variáveis por vírgula), sem `/` no fim e sem curinga |

### Secrets

| Nome | Uso |
|---|---|
| `GCP_WORKLOAD_IDENTITY_PROVIDER` | Provider do Workload Identity Federation (`projects/<n>/locations/global/workloadIdentityPools/github/providers/github`) |
| `GCP_SERVICE_ACCOUNT` | Service account de deploy (`deployer@<projeto>.iam.gserviceaccount.com`) |
| `DB_URL` | JDBC do Supabase (`jdbc:postgresql://<host>:5432/postgres?sslmode=require`) |
| `DB_USERNAME` / `DB_PASSWORD` | Credenciais do Postgres do Supabase |
| `CLOUDFLARE_API_TOKEN` | Token com permissão "Cloudflare Pages: Edit" |
| `CLOUDFLARE_ACCOUNT_ID` | ID da conta Cloudflare |
| `JWT_SECRET` | Chave HS256 dos access tokens, em Base64 com pelo menos 32 bytes. Gere com `openssl rand -base64 48`. Trocar a chave derruba os access tokens em uso (os apps renovam pelo refresh). Pode morar no Secret Manager (`jwt-secret`); ver "Secrets da API no Secret Manager" |
| `ANDROID_KEYSTORE_BASE64` | Keystore (`.jks`) de assinatura do APK, em base64 numa linha só. Ver "Chave de assinatura do APK" |
| `ANDROID_KEYSTORE_PASSWORD` | Senha do keystore (a mesma da chave, no formato PKCS12) |
| `ANDROID_KEY_ALIAS` | Alias da chave no keystore (`spendly`) |
| `BREVO_API_KEY` | Chave de API v3 do Brevo (plano gratuito, 300 e-mails/dia). Opcional: sem ela a API só registra os e-mails no log. Pode morar no Secret Manager (`brevo-api-key`) |
| `PROXY_SHARED_SECRET` | Segredo que o proxy `/v1` do Cloudflare Pages e a API compartilham (`openssl rand -base64 32`). Com ele, o limite de tentativas por IP (ADR 0075) enxerga o IP real do navegador; sem ele a API usa o IP de quem conectou, que na web é o do Cloudflare, igual para todos. Opcional; depois de cadastrar, publique a API e a web. A API também pode lê-lo do Secret Manager |

Variable: `BACKUP_AGE_PUBLIC_KEY`, a chave pública age (`age1...`) que criptografa o backup diário; a privada fica só com o Gildo (ver [backup.md](backup.md)).

Variable (opcional): `MCP_CONSENT_URL`, endereço da tela `/autorizar` da web (ver [mcp.md](mcp.md)); defina depois do deploy da web.

Variable (opcional): `FCM_PROJECT_ID`, o ID do projeto no Firebase; sem ela os avisos do casal só vão para o log (ver "Avisos do casal (FCM)").

Variable (não secreta): `BREVO_SENDER_EMAIL`, o remetente verificado no Brevo (obrigatória quando `BREVO_API_KEY` existe).

### Chave de assinatura do APK

O Android só atualiza um app instalado se o APK novo tiver a mesma assinatura. Sem os secrets
`ANDROID_*`, o `mobile.yml` assina com a chave de debug do runner, que muda a cada build: o
APK sai com um aviso e só instala depois de desinstalar o app. Para gerar a chave (uma vez,
com o `keytool` do JDK ou do Android Studio):

```sh
keytool -genkeypair -v -storetype PKCS12 -keystore spendly-release.jks \
  -alias spendly -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=Spendly"
base64 -w0 spendly-release.jks > spendly-release.jks.b64   # macOS: base64 -i spendly-release.jks | tr -d '\n' > spendly-release.jks.b64
```

Cadastre o conteúdo do `.b64` em `ANDROID_KEYSTORE_BASE64`, a senha em
`ANDROID_KEYSTORE_PASSWORD` e `spendly` em `ANDROID_KEY_ALIAS`. Guarde o `.jks` e a senha fora
do repositório (gerenciador de senhas): perder a chave obriga a desinstalar o app de novo. O
log do build mostra o SHA-256 do certificado, para conferir que é sempre o mesmo.

### Avisos do casal (FCM)

Os avisos no celular ([ADR 0053](adr/0053-avisos-do-casal-por-fcm.md)) usam o Firebase Cloud Messaging, que não tem
custo em qualquer plano. Configuração, uma vez:

1. No [console do Firebase](https://console.firebase.google.com), crie um projeto (se o projeto do Google Cloud já tem faturamento, o Firebase o coloca no plano Blaze; o FCM continua sem custo) e adicione o app
   Android com o pacote `app.spendly.spendly`.
2. Dê à conta de serviço do Cloud Run (a padrão do Compute Engine, `<nº do projeto>-compute@developer.gserviceaccount.com`)
   o papel **Administrador da API Firebase Cloud Messaging** (`roles/firebasecloudmessaging.admin`) no projeto do
   Firebase. Se for o mesmo projeto do Cloud Run, basta isso; se for outro, a API do FCM também precisa estar ativa
   no projeto do Cloud Run.
3. Cadastre a Variable `FCM_PROJECT_ID` com o ID do projeto do Firebase.
4. Cadastre estas Variables para o APK (valores do app Android, em Configurações do projeto, `google-services.json`):
   `FIREBASE_API_KEY` (`current_key`), `FIREBASE_APP_ID` (`mobilesdk_app_id`), `FIREBASE_MESSAGING_SENDER_ID`
   (`project_number`) e `FIREBASE_PROJECT_ID` (`project_id`). No Google Cloud, restrinja a chave de API ao app Android.

Sem as variáveis `FIREBASE_*` o APK sai sem o recurso (a tela Avisos mostra "indisponível").

O aviso de limite por categoria ([ADR 0055](adr/0055-limite-mensal-por-categoria.md)) usa a mesma configuração; não há
nada novo a cadastrar.

### Secrets da API no Secret Manager

[ADR 0076](adr/0076-secrets-da-api-no-secret-manager.md). Estas quatro variáveis da API podem vir do Google Secret
Manager em vez do GitHub Secrets: o Cloud Run lê o valor ao subir a instância e ele deixa de aparecer na configuração do
serviço. O deploy decide sozinho, a cada publicação, olhando se o secret existe:

| Variável da API | Secret no Secret Manager | Se o secret não existir | Também usada por |
|---|---|---|---|
| `DB_PASSWORD` | `db-password` | usa o GitHub Secrets `DB_PASSWORD` (obrigatório nesse caso) | backup (`backup-banco.yml`) |
| `JWT_SECRET` | `jwt-secret` | usa o GitHub Secrets `JWT_SECRET` (obrigatório nesse caso) | só a API |
| `BREVO_API_KEY` | `brevo-api-key` | usa o GitHub Secrets `BREVO_API_KEY` (opcional) | só a API |
| `PROXY_SHARED_SECRET` | `proxy-shared-secret` | usa o GitHub Secrets `PROXY_SHARED_SECRET` (opcional) | build da web |

Por isso mergear a mudança antes do cadastro não quebra nada. `DB_URL` e `DB_USERNAME` continuam só no GitHub Secrets.

**O backup e a web seguem lendo do GitHub.** `DB_PASSWORD` e `PROXY_SHARED_SECRET` precisam existir nos dois lugares, com
o mesmo valor. Ao trocar um deles, troque nos dois: no Secret Manager (nova versão) e no GitHub Secrets; senão a API e o
backup, ou a API e a web, passam a divergir. Já `JWT_SECRET` e `BREVO_API_KEY` podem sair do GitHub depois do cadastro.

Cadastro, uma vez (console do Google Cloud, no projeto do Spendly):

1. Abra o [Secret Manager](https://console.cloud.google.com/security/secret-manager) e ative a API, se pedido.
2. **Criar secret** para cada nome da tabela (`db-password`, `jwt-secret`, `brevo-api-key` e, se você usa o limite por
   IP, `proxy-shared-secret`), colando o valor no campo "Valor do secret" e deixando o resto como está. Onde obter:
   - `db-password`: a senha atual do banco do Supabase, a mesma do GitHub Secrets `DB_PASSWORD`. O GitHub não mostra
     secrets cadastrados; se você não a tem guardada, vá em [Supabase](https://supabase.com/dashboard/project/_/settings/database)
     (Project Settings, Database), **Reset database password**, e use a nova nos dois lugares. Efeito: a senha antiga
     para de valer na hora, então atualize `DB_PASSWORD` no GitHub Secrets e o secret `db-password` antes de publicar, e
     publique a API logo em seguida (as instâncias em execução perdem a conexão com o banco até a nova revisão). O
     backup diário usa o GitHub Secrets e falha até você atualizá-lo.
   - `jwt-secret`: o valor atual, se tiver; senão gere um novo com `openssl rand -base64 48`. Efeito: os access tokens
     em uso deixam de valer e os apps renovam a sessão pelo refresh, sem perder a conta.
   - `brevo-api-key`: no [Brevo](https://app.brevo.com/settings/keys/api), **Chaves de API**, gere uma nova chave v3
     (a existente não é mostrada de novo) e apague a antiga depois.
   - `proxy-shared-secret`: o mesmo valor do GitHub Secrets `PROXY_SHARED_SECRET`; se não o tiver, gere outro com
     `openssl rand -base64 32`, grave nos dois lugares e publique a API e a web (workflows `api` e `web`).
3. Abra cada secret, aba **Permissões**, **Conceder acesso**: a conta de serviço de execução do Cloud Run (a padrão do
   Compute, `<nº do projeto>-compute@developer.gserviceaccount.com`) com o papel **Acessante de secret do Secret
   Manager**. A conta fica em [IAM](https://console.cloud.google.com/iam-admin/iam).
4. No mesmo lugar, dê à conta de serviço de deploy (`GCP_SERVICE_ACCOUNT`) o papel **Leitor do Secret Manager**, para o
   deploy conseguir verificar que cada secret existe. Sem esse papel o deploy trata o secret como inexistente e segue com
   o GitHub Secrets (o log mostra o aviso).
5. Publique a API (Actions, workflow [`api`](https://github.com/gildo-cordeiro/spendly/actions/workflows/api.yml),
   **Run workflow**) e confira `/health` e um login. Depois apague `JWT_SECRET` e `BREVO_API_KEY` do GitHub Secrets.

Cota grátis (6 versões ativas e 10 mil acessos por mês por conta de faturamento,
[preços](https://cloud.google.com/secret-manager/pricing)): são 4 secrets com 1 versão cada, 5 durante uma troca. Para
trocar um valor, adicione uma **Nova versão** (a API usa `latest`; publique de novo para as instâncias pegarem) e
**destrua** a versão antiga: desabilitada ainda conta como ativa. Os acessos acontecem quando uma instância sobe, bem
abaixo do limite.

## Checklist de release

Produção: API no Cloud Run, web no Cloudflare Pages e APK como artefato do workflow. Cada app publica sozinho no merge
na `main` quando a sua pasta muda; o checklist serve para a primeira publicação, para mudanças de configuração e para
conferir um release.

**Antes do merge**

- [ ] PR com os checks verdes (`pr-checks` e o workflow do app) e o agente de revisão do app rodado.
- [ ] Contrato OpenAPI regenerado e commitado junto, se a API mudou (`./gradlew build` em `apps/api`).
- [ ] Migração Flyway nova (`V<n>__descricao.sql`) sem editar nenhuma já aplicada.
- [ ] Variable ou Secret novo cadastrado antes do merge, quando a mudança exige (tabelas acima).
- [ ] ADR e documentação afetada no mesmo PR.

**Configuração de produção**

- [ ] `CORS_ALLOWED_ORIGINS` só com as origens da web, sem `/` no fim e sem curinga; a API no perfil `prod` não sobe sem ela.
- [ ] `DB_URL`, `DB_USERNAME`, `DB_PASSWORD` e `JWT_SECRET` definidos (no GitHub Secrets ou no Secret Manager).
- [ ] `API_BASE_URL` aponta para a URL do Cloud Run; se mudou, rode o `web.yml` manualmente e gere um APK novo.
- [ ] `PROXY_SHARED_SECRET` igual na API e na web, quando usado.

**Depois do deploy**

- [ ] Workflow `api` verde e `GET <API_BASE_URL>/health` devolve `UP`.
- [ ] Web abre em `https://<projeto>.pages.dev`, faz login e carrega o resumo (confirma o proxy `/v1` e o CORS).
- [ ] Se houve migração, as telas que usam a tabela nova carregam sem erro.
- [ ] Se o APK mudou, baixe o artefato do `mobile.yml` e confira que instala por cima (mesma assinatura).
- [ ] O backup diário do dia seguinte rodou (ver [backup.md](backup.md)).

**Se algo der errado:** no Cloud Run, mande 100% do tráfego de volta para a revisão anterior; na web, republique o
commit anterior rodando o `web.yml` na `main` depois de reverter. Migrações não voltam sozinhas: corrija com uma
migração nova.

## Ambientes da API

A API tem três perfis do Spring. Toda configuração vem de variáveis de ambiente; nenhum
segredo fica em `application*.yml`.

| Perfil | Quando | Banco | CORS |
|---|---|---|---|
| `local` | padrão, sem `SPRING_PROFILES_ACTIVE` | Postgres do `compose.yaml` (sobrescreva com `DB_*`) | `localhost:5173` e `localhost:4173` (sobrescreva com `CORS_ALLOWED_ORIGINS`) |
| `test` | testes (`@ActiveProfiles("test")`) | Testcontainers | origens fixas de teste |
| `prod` | imagem Docker / Cloud Run | `DB_URL`, `DB_USERNAME`, `DB_PASSWORD` obrigatórias | `CORS_ALLOWED_ORIGINS` obrigatória |

O `JWT_SECRET` é obrigatório no `prod`; em `local` e `test` há uma chave fixa de desenvolvimento.

No perfil `prod` não há valor padrão: se faltar alguma variável (ou `CORS_ALLOWED_ORIGINS`
vier vazia), a API não sobe e o deploy falha, em vez de rodar com configuração errada.

`EMAIL_VERIFICATION_URL` é opcional: é a página da web que recebe o link de verificação de
e-mail (`?token=...`). Sem ela, vale `https://spendly-web-cgr.pages.dev/verificar-email` (em
`local`, `http://localhost:5173/verificar-email`). Sem `BREVO_API_KEY` o e-mail não é enviado:
em `local` o corpo (com o link) vai para o log.

`PASSWORD_RESET_URL` também é opcional: página da web do link de recuperação de senha
(`?token=...`). Sem ela, vale `https://spendly-web-cgr.pages.dev/redefinir-senha` (em `local`,
`http://localhost:5173/redefinir-senha`).

`INVITATION_URL` também é opcional: página da web do convite da conta compartilhada (`?token=...`). Sem
ela, vale `https://spendly-web-cgr.pages.dev/convite` (em `local`, `http://localhost:5173/convite`).

## Serviços

- **Google Cloud**: passo a passo em [docs/infra/google-cloud.md](infra/google-cloud.md).
- **Supabase**: crie um projeto gratuito (região `sa-east-1`, perto do Cloud Run), copie a
  connection string (Settings → Database) para `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`. Use a
  conexão direta ou o pooler em modo sessão, porque o Flyway precisa de sessão.
- **Cloudflare Pages**: crie o projeto com "Direct Upload" (sem conectar o Git) com o nome
  de `CLOUDFLARE_PAGES_PROJECT` e gere um API token com "Cloudflare Pages: Edit".

## Imagem da API

- As imagens base do `apps/api/Dockerfile` ficam fixadas por tag e digest; o Dependabot (`docker`, mensal) propõe a atualização.
- `-XX:TieredStopAtLevel=1` (só o compilador C1) fica ligado para reduzir o tempo de partida a frio no Cloud Run, com escala
  a zero. Não foi medido contra o JIT completo; vale medir se a API passar a ter carga contínua.
- O serviço roda com `--memory=1Gi`. Com 512Mi a instância travou sem responder (504 em 300 s, sem log) com a memória do
  container acima de 90%. No plano gratuito do Cloud Run os 360 mil GiB-s por mês dão 100 h de instância ativa a 1Gi, e o
  limite de CPU (1 vCPU, 50 h) acaba antes, então a memória maior não passa a cobrar.
- O repositório `spendly` do Artifact Registry tem política de limpeza, configurada pelo console (não está no código): apaga
  versões com mais de 1 dia e mantém as 9 mais recentes, cerca de 3 publicações, porque cada publicação cria 3 versões
  (índice com a tag do commit, imagem e atestado). Mantém a imagem da revisão no ar e uma folga para voltar versão. O
  armazenamento passa de 0,5 GB grátis se não houver limpeza.
