# 0070. Meus dados e Configurações organizadas por tema

- Status: aceito
- Data: 2026-12-28
- Complementa: [0023](0023-conta-compartilhada-e-registros-pessoais.md)

## Contexto

O Gildo sentiu falta de um lugar para editar os próprios dados (issue #401). Ao mesmo tempo, Conta compartilhada e Acerto
de contas eram itens soltos do menu e Configurações misturava tudo numa lista só.

## Decisão

- **API.** `PATCH /v1/account` edita o nome. `PUT /v1/account/password` troca a senha: exige a senha atual (erro
  `INVALID_CURRENT_PASSWORD`, 400, para o cliente não confundir com sessão expirada), conta nas tentativas do
  `LoginThrottle` e encerra as sessões dos outros aparelhos, mantendo a que fez a troca.
- **E-mail só leitura por ora.** Trocar o e-mail exige confirmar o endereço novo por link e, portanto, o envio de
  e-mail (Brevo) funcionando em produção; fica para uma entrega própria.
- **Web.** Configurações ganha três abas: Meus dados, Casal (conta compartilhada e acerto de contas completos) e
  Preferências (dias de salário, aparência, mascote). A aba atual vai em `?aba=`. Conta compartilhada e Acerto de contas saem
  do menu lateral; `/conta-compartilhada` e `/acerto-de-contas` redirecionam para `?aba=casal`, para links antigos
  (convites, avisos) não quebrarem. A aba Casal aparece também no perfil Pessoal, para quem ainda não tem casal poder
  convidar.
- **App.** Configurações vira lista por seções (Conta, Casal, Preferências, Segurança e dados) e ganha a tela Meus
  dados. Conta compartilhada e Acerto de contas saem do menu da conta, que leva a Meus dados pelo topo.

## Consequências

- Nome e senha dependem só da API atual; nada de e-mail novo é enviado.
- A foto do perfil ficou de fora: o Spendly ainda não guarda imagens.
