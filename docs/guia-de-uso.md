# Guia rápido de uso

Para quem usa o Spendly no dia a dia, no app (Android) e na web. Os dois mostram os mesmos dados; as regras
financeiras (totais, 50/30/20, parcelas, saldos) são calculadas pela API.

## Primeiros passos

1. Crie a conta (cadastro com e-mail e senha) e entre. O e-mail de verificação não bloqueia o login.
2. Esqueceu a senha? Use "Esqueci minha senha" na tela de entrada; o link chega por e-mail.
3. As categorias iniciais já vêm criadas, cada uma com sua classificação 50/30/20 (Necessidades, Desejos, Poupança).
4. Cadastre seus cartões (fechamento e vencimento) para as compras de crédito caírem na fatura certa.

## Perfil Pessoal e Casal

O seletor no topo escolhe o perfil ativo. Tudo o que você registra vai para o perfil ativo: despesas do perfil Casal
contam uma única vez no orçamento conjunto e não se misturam com as pessoais.

- **Vincular o casal:** na web, em Conta compartilhada, convide a outra pessoa por e-mail. O convite chega com um link.
- **Sair:** qualquer um dos dois pode desfazer o vínculo. Quem sai fica com o Pessoal; os registros do casal ficam com
  quem permanece.
- **Acerto de contas:** informe quem pagou cada despesa e a divisão do mês; a tela Acerto de contas mostra quanto cada
  um deve ao outro e guarda os acertos feitos.

## Lançar despesas e receitas

Use o botão "+" (web e app). Na web, tudo o que se adiciona ou edita abre num modal.

- **Despesa:** valor, data, categoria, forma de pagamento e, se for o caso, cartão e número de parcelas. Compra
  parcelada gera as parcelas nos meses certos, com a soma igual ao total.
- **Já paguei:** Pix, débito e dinheiro à vista entram como pagos (dá para desmarcar); crédito, parcelada, fixa e data
  futura entram pendentes.
- **Despesa fixa:** repete todo mês, com data limite opcional.
- **Receita:** pode ser fixa e ter categoria. "Já caiu" marca uma receita futura como recebida.
- **Fatura do cartão:** toque no cartão (app) ou em "Ver faturas" (web) para abrir a Fatura: troque de mês e de cartão, veja situação, fechamento, vencimento e todas as compras. Pague a fatura de uma vez; as parcelas do mês de vencimento são marcadas como pagas. As compras abrem ordenadas pela data de lançamento (quando foram registradas); dá para ordenar também por data da compra, valor e nome. Editar e arquivar o cartão ficam na Fatura.

## Telas

| Onde | O que mostra |
|---|---|
| Web: Dashboard / App: Resumo | Total do mês, Saldo livre até o próximo salário, gastos por categoria, receitas e despesas e alertas de limite |
| Web: Planilha / App: Planilha | Lista do mês com filtros, seleção em lote e total dos itens filtrados; no crédito, cada despesa mostra o cartão (cor e nome) |
| Web: Categorias | Categorias, classificação 50/30/20, ícone, limite mensal e arquivar |
| Web: Cartões | Cartões com a fatura do mês (paga ou em aberto, com Pagar e Desfazer) e as vencidas ainda em aberto; "Ver faturas" abre a Fatura de qualquer mês |
| Web: Compromissos | Parcelas por mês e fim de cada compra parcelada |
| Web: Planejamento / App: Planejamento | Orçamento 50/30/20 do mês, com opção de repetir o mês anterior |
| Web: Metas | Metas, reserva de emergência, guardar e retirar (transferência: mexe no saldo sem virar despesa nem receita) |
| Web: Configurações / App: Configurações | Meus dados (nome e senha), Casal e Preferências (tema, dias de salário, avisos) |
| App: Tarefas | O que vence ou foi comprado hoje |

O histórico mês a mês e a exportação para planilha ficam no Dashboard e na Planilha da web.

## Só no app

- **Lembretes** locais de vencimento.
- **Avisos do casal** (tela Avisos do casal): quando o outro lança uma despesa ou receita no Casal, ou paga uma fatura.
  Cada um liga e desliga, e pode esconder o valor.
- **Importar das notificações do banco:** Pix e compras viram sugestões para importar; o que for importado aparece em
  Tarefas.
- **Trava do app** por biometria ou PIN do celular, com pedido de novo após 5 minutos.
- **Modo escuro** e atalhos de lançamento rápido na tela inicial.

## Lançar por IA

Para lançar e consultar finanças conversando, conecte o Claude ao servidor MCP do Spendly: [mcp.md](mcp.md).

## Dúvidas comuns

- **A despesa não aparece no mês:** confira o perfil ativo (Pessoal ou Casal) e o mês selecionado. Compra no crédito
  cai no mês do vencimento da fatura, não no da compra.
- **O Saldo livre está estranho:** confira os dias de salário em Configurações e o ponto de partida do saldo da conta.
- **O app diz "indisponível" em Avisos:** o APK foi gerado sem as variáveis do Firebase ([deploy.md](deploy.md)).
