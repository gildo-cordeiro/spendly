# 0043. Importar despesas das notificações do banco (Android)

- Status: aceito
- Data: 2026-12-21

## Contexto

Registrar cada compra à mão é o maior atrito do app (issue #223). Os bancos já avisam cada compra por notificação.

## Decisão

- Só Android: o iOS não deixa um app ler notificações de outros apps.
- O app tem um `NotificationListenerService` nativo próprio (Kotlin, sem pacote de terceiros) e o usuário libera o
  "Acesso a notificações" nas configurações do aparelho. O Android mantém o serviço ligado: ele grava, em
  `SharedPreferences` nativo, só as notificações dos bancos escolhidos, mesmo com o app fechado, e o Flutter lê a fila
  ao abrir e a cada 15 s enquanto está aberto. Nada sai do celular: o texto é lido e interpretado no app.
- Só os bancos escolhidos pelo usuário são lidos (hoje Itaú, `com.itau`, e Nubank, `com.nu.production`; no Itaú, também o Pix enviado).
- Uma notificação vira um rascunho ("Para revisar") guardado em `shared_preferences`, com valor, estabelecimento, data e
  final do cartão quando houver. O rascunho não é despesa: o usuário toca, o formulário abre preenchido e a despesa é
  salva pela API como qualquer outra. Valor em centavos inteiros, sem ponto flutuante.
- Nada vira despesa sozinho: o rascunho fica fora de totais e orçamento até o usuário confirmar no formulário.
- Havendo rascunhos, um lembrete local único (20h por padrão, ajustável em Lembretes; America/Fortaleza) avisa e, ao tocar, abre a revisão para revisar; sem rascunhos ele é cancelado.
- O app tem um sino de notificações na barra do topo, sempre visível. O selo soma os avisos: as compras "Para revisar" (só Android, quando a importação existe) e as parcelas que vencem hoje e ainda não foram pagas. Ao tocar no sino, abre uma tela cheia de notificações, com um cartão por aviso; "Para revisar" abre a tela de revisão e "Vence hoje" abre a despesa. Novos tipos de aviso entram nessa tela.
- Notificações já vistas ficam registradas (até 300) para que um rascunho descartado não volte ao reler as notificações
  ativas.
- O interpretador (`PurchaseParser`) é genérico: exige palavra de compra, descarta entradas (recebido, estorno,
  depósito) e lê `R$ 0,00` e `em <estabelecimento>`.
- Exceção (issue #367): "Pix recebido" / "Você recebeu R$ X de NOME" vira rascunho de **receita** (`isIncome`), listado em
  "Para revisar" com o valor em verde e "+". Ao tocar, abre o formulário de receita preenchido (descrição "Pix de NOME",
  valor e data); a receita só existe depois de confirmada. Estorno, reembolso, devolução e cashback seguem ignorados, e
  entradas sem a palavra "Pix" (transferência recebida, depósito) também.
  Depois de confirmada, a receita aparece na aba Tarefas, no dia da data dela, em verde com "+" e sem status de pagar;
  receitas lançadas à mão aparecem do mesmo jeito. Tocar numa receita abre a folha de detalhes (valor, categoria, data, mês de referência, se é fixa) com Editar e Excluir; a receita não guarda quem registrou nem pode ser movida entre Pessoal e Casal, então esses itens ficam de fora. O app lê `GET /v1/incomes` do mês do dia e dos vizinhos (o mês de
  referência pode diferir do mês da data) e filtra pela data; não há mudança na API. Os textos reais de cada banco ainda precisam ser confirmados.

## Consequências

- A fila nativa guarda no máximo 200 notificações e só dos bancos escolhidos. Se o usuário desligar o acesso, nada é
  gravado.
- Cada banco pode mudar o texto; o formato fica isolado no `PurchaseParser` e coberto por testes.
- APK instalado fora da loja pode exigir "Permitir configurações restritas" antes de liberar o acesso.
