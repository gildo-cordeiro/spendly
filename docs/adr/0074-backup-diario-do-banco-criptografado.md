# 0074. Backup diário do banco, criptografado, no GitHub Actions

- Status: aceito
- Data: 2026-12-29

## Contexto

O Supabase gratuito não oferece backups restauráveis por nós, e o orçamento é zero (issue #53). O repositório é
público, então artifacts de workflows podem ser baixados por outras pessoas logadas no GitHub.

## Decisão

- `backup-banco.yml` roda todo dia às 05:30 UTC: `pg_dump` 17 do schema `public` (formato custom, sem owner e sem
  privilégios), cifrado com `age` e a chave pública guardada na Variable `BACKUP_AGE_PUBLIC_KEY`.
- O dump é cifrado em pipe, sem arquivo em claro, e vira artifact com retenção de 30 dias. A chave privada fica só com o
  Gildo, fora do GitHub.
- Reaproveita os secrets `DB_URL`, `DB_USERNAME` e `DB_PASSWORD` da API; o script extrai host, porta e banco da URL JDBC
  e recusa um `pg_dump` mais antigo que o servidor.
- Falha do workflow avisa por e-mail pelo próprio GitHub. O `supabase-keepalive.yml` religa o agendamento para o caso de
  o GitHub desativá-lo por inatividade.
- `scripts/backup/restore.sh` restaura só em banco vazio e fora do Supabase; `backup-teste.yml` prova o ciclo
  backup, criptografia e restauração com dados fictícios.

## Consequências

- Perdemos no máximo cerca de um dia de lançamentos. Quem perder a chave privada perde a capacidade de abrir as cópias.
- Os schemas internos do Supabase não entram no backup; o app não os usa.
- Artifacts ocupam o armazenamento gratuito do GitHub (cópias pequenas, 30 dias).
