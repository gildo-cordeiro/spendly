# 0007. Guardar tokens opacos só como hash e enviar e-mails depois do commit

- Status: Aceita
- Data: 2026-12-13

## Contexto

O cadastro (issue #16) precisa de um token de verificação de e-mail, e as próximas issues trazem
outros tokens de uso único com o mesmo formato: refresh token (#17), recuperação de senha (#18) e
convite da conta compartilhada. O repositório é público e o banco fica num serviço gratuito de
terceiros, então um vazamento do banco não pode entregar tokens utilizáveis. O envio de e-mail
será pelo Brevo (#15), que ainda não está integrado, e uma falha nele não pode desfazer o cadastro.

## Decisão

- **Tokens opacos:** 32 bytes de `SecureRandom` em Base64 URL sem padding. No banco fica só o
  SHA-256 em hexadecimal, com índice único. Como o token tem 256 bits de entropia, um hash rápido
  basta (BCrypt fica para senhas). Validade e uso único ficam em colunas (`expires_at`,
  `used_at`), e o consumo é um `UPDATE` condicional, atômico sob concorrência.
- **Envio de e-mail atrás da interface `EmailSender`.** Os casos de uso publicam um evento e um
  `@TransactionalEventListener` envia depois do commit. Erro no envio é logado e não muda a
  resposta; o usuário pode pedir reenvio. Até a #15, a implementação só registra no log (o corpo,
  com o link, apenas no perfil `local`).
- **Reenvio de verificação** responde sempre 202, com intervalo mínimo de 1 minuto por conta.

## Alternativas consideradas

- JWT assinado como token de verificação: dispensa tabela, mas não dá uso único nem revogação.
- BCrypt nos tokens: lento sem ganho, já que o token não é adivinhável como uma senha.
- Enviar o e-mail dentro da transação: um rollback depois do envio mandaria link para uma conta
  que não existe, e a latência do provedor seguraria a conexão do banco.

## Consequências

- A #15 só troca a implementação de `EmailSender`. Antes de ligar o Brevo, falta um limite por IP
  em cadastro e reenvio (para não esgotar a cota de 300 e-mails/dia) e avaliar envio assíncrono.
- Refresh token, recuperação de senha e convites reaproveitam o mesmo formato de token.
- Tabelas novas no `public` do Supabase ligam RLS na própria migração, sem policies: a API acessa
  como dona e a Data API fica fechada.
