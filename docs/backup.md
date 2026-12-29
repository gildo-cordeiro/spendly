# Backup do banco

Todo dia, às 05:30 UTC (02:30 em Fortaleza), o workflow `backup-banco.yml` gera uma cópia do
schema `public` do Postgres do Supabase com `pg_dump` 17 (a mesma versão do Supabase), criptografa
na hora com [age](https://github.com/FiloSottile/age) e guarda o arquivo como artifact por 30 dias.
A decisão está no [ADR 0074](adr/0074-backup-diario-do-banco-criptografado.md).

- O workflow só lê o banco e não altera nada.
- O repositório é público e artifacts podem ser baixados por outras pessoas logadas no GitHub, por isso
  nada sai sem criptografia: o `pg_dump` escreve direto no `age`, sem arquivo em claro, e a senha do banco
  é mascarada no log.
- O GitHub avisa por e-mail quando um workflow agendado falha (para quem editou o cron por último).
  Confira em **Settings → Notifications → Actions** que o aviso de workflows com falha está ligado.
- Perdendo o banco, restauramos a cópia mais recente e perdemos no máximo um dia de lançamentos.

## Configuração (uma vez)

1. Gere o par de chaves **no seu computador** (instale o `age`: `brew install age`, `apt install age`
   ou baixe em https://github.com/FiloSottile/age/releases):

   ```bash
   age-keygen -o spendly-backup-chave.txt
   ```

   O comando imprime `Public key: age1...`. Essa é a chave pública.
2. Guarde `spendly-backup-chave.txt` (a chave **privada**) em lugar seguro e fora do GitHub: gerenciador
   de senhas e uma cópia offline. **Sem ela as cópias não abrem**, e quem a tiver abre todas as cópias.
   Nunca a cole em chat, issue, PR ou no repositório.
3. Em **Settings → Secrets and variables → Actions → Variables**, crie `BACKUP_AGE_PUBLIC_KEY` com a
   chave pública (`age1...`). Ela não é secreta.
4. Os secrets `DB_URL`, `DB_USERNAME` e `DB_PASSWORD` já existem (são os da API). O `DB_URL` precisa
   apontar para o session pooler do Supabase (porta 5432), que aceita `pg_dump`.
5. Rode **Actions → backup-banco → Run workflow** uma vez e confira que ficou verde e que o artifact
   `backup-banco-<run>` apareceu.

## Restaurar

Restaure sempre em um banco **separado e vazio**, nunca por cima do de produção. Para trocar a produção,
restaure primeiro num projeto novo do Supabase (ou num Postgres local), confira os dados e só então
aponte `DB_URL`, `DB_USERNAME` e `DB_PASSWORD` para ele.

```bash
# 1. baixe o artifact em Actions → backup-banco → (execução) → Artifacts e descompacte
# 2. suba um Postgres 17 vazio para conferir, por exemplo:
docker run -d --name restauracao -e POSTGRES_PASSWORD=teste -p 5432:5432 postgres:17
psql "postgresql://postgres:teste@localhost:5432/postgres" -c 'create database spendly'
# 3. restaure (precisa de age, psql e pg_restore 17)
scripts/backup/restore.sh spendly-AAAAMMDD-HHMM.dump.age spendly-backup-chave.txt \
  "postgresql://postgres:teste@localhost:5432/spendly"
```

O script recusa destino do Supabase e banco que já tenha tabelas em `public`.

O dump cobre só o schema `public`, que tem todos os dados do Spendly e o histórico do Flyway. Os
schemas internos do Supabase (`auth`, `storage`...) não são usados pelo app. Num projeto novo, rode
a restauração antes de subir a API para o Flyway encontrar o histórico pronto.

## Teste automático

`backup-teste.yml` roda em PRs que mexem em `scripts/backup/**`: cria dados fictícios num Postgres
temporário, faz backup com uma chave descartável, confirma que o arquivo não tem texto legível,
restaura em outro banco e compara contagem e soma. Não usa nenhum secret.

## Agendamentos desligados por inatividade

O GitHub desativa workflows agendados de repositórios públicos após 60 dias sem atividade no
repositório. O `supabase-keepalive.yml` religa o `backup-banco.yml` a cada execução, e o repositório
recebe commits com frequência. Se algum dia o backup parar, veja em **Actions** se o workflow está
desativado e clique em **Enable workflow**.

## Trocar a chave

Gere um novo par, atualize `BACKUP_AGE_PUBLIC_KEY` e guarde a chave antiga enquanto houver cópias
feitas com ela (até 30 dias).
