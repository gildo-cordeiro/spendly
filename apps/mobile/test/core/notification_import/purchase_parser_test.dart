import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/notification_import/bank.dart';
import 'package:spendly/core/notification_import/bank_notification.dart';
import 'package:spendly/core/notification_import/purchase_draft.dart';
import 'package:spendly/core/notification_import/purchase_parser.dart';

BankNotification notification({
  String packageName = 'com.nu.production',
  String title = 'Compra no débito aprovada',
  String text = 'Compra de R\$ 17,00 em ACADEMIA CEMI',
}) {
  return BankNotification(
    packageName: packageName,
    title: title,
    text: text,
    postedAt: DateTime(2026, 12, 21, 18, 30),
  );
}

void main() {
  const parser = PurchaseParser();

  test('lê valor e estabelecimento de uma compra', () {
    final draft = parser.parse(notification())!;

    expect(draft.bank, Bank.nubank);
    expect(draft.amountCents, 1700);
    expect(draft.description, 'ACADEMIA CEMI');
    expect(draft.date, DateTime(2026, 12, 21));
  });

  test('lê valores com milhar e o final do cartão', () {
    final draft = parser.parse(
      notification(
        packageName: 'com.itau',
        text: 'Compra aprovada de R\$ 1.234,56 em LOJA X, cartão final 1234.',
      ),
    )!;

    expect(draft.bank, Bank.itau);
    expect(draft.amountCents, 123456);
    expect(draft.description, 'LOJA X');
    expect(draft.cardLastDigits, '1234');
  });

  test('lê a compra do Itaú com data e nome do cartão', () {
    final draft = parser.parse(
      notification(
        packageName: 'com.itau',
        title: 'Sua compra foi aprovada',
        text:
            'Olá! Compra aprovada de R\$ 6,00 em Loja Teste no dia 20/12 às '
            '00:35 no seu cartão Exemplo. Boas compras.',
      ),
    )!;

    expect(draft.amountCents, 600);
    expect(draft.description, 'Loja Teste');
    expect(draft.date, DateTime(2026, 12, 20));
    expect(draft.cardLastDigits, isNull);
  });

  test('lê a compra no crédito do Nubank e limpa o nome', () {
    final draft = parser.parse(
      notification(
        title: 'Compra no crédito aprovada',
        text: 'Compra de R\$ 342,08 APROVADA em Mercado Teste para o cartão com final 0000.',
      ),
    )!;

    expect(draft.amountCents, 34208);
    expect(draft.description, 'Mercado Teste');
    expect(draft.cardLastDigits, '0000');
    expect(draft.paymentMethod, 'CREDIT');

    final noisy = parser.parse(
      notification(
        title: 'Compra no crédito aprovada',
        text: 'Compra de R\$ 12,90 APROVADA em Uber UBER * PENDING para o cartão com final 0000.',
      ),
    )!;
    expect(noisy.description, 'Uber');
  });

  test('compras iguais em horários diferentes não se juntam', () {
    final first = parser.parse(notification())!;
    final second = parser.parse(
      BankNotification(
        packageName: 'com.nu.production',
        title: 'Compra no débito aprovada',
        text: 'Compra de R\$ 17,00 em ACADEMIA CEMI',
        postedAt: DateTime(2026, 12, 21, 18, 31),
      ),
    )!;

    expect(first.id, isNot(second.id));
  });

  test('propaganda com valor não é despesa', () {
    expect(
      parser.parse(
        notification(
          title: 'Dinheiro na conta',
          text: 'Concorra a R\$ 1 milhão com o seu cartão.',
        ),
      ),
      isNull,
    );
  });

  test('Pix enviado vira rascunho com o favorecido', () {
    final draft = parser.parse(
      notification(
        packageName: 'com.itau',
        title: 'Feito. Pix enviado',
        text: 'Você enviou R\$ 40,00 para Maria Teste, CPF 000.000.000-00.',
      ),
    )!;

    expect(draft.amountCents, 4000);
    expect(draft.description, 'Pix para Maria Teste');
  });

  test('data de dezembro lida em janeiro é do ano anterior', () {
    final draft = parser.parse(
      BankNotification(
        packageName: 'com.itau',
        title: 'Sua compra foi aprovada',
        text: 'Compra aprovada de R\$ 6,00 em Loja no dia 31/12 às 23:50.',
        postedAt: DateTime(2027, 1, 1, 0, 10),
      ),
    )!;

    expect(draft.date, DateTime(2026, 12, 31));
  });

  test('sem estabelecimento usa o nome do banco', () {
    final draft = parser.parse(
      notification(text: 'Compra aprovada de R\$ 9,90'),
    )!;

    expect(draft.description, 'Compra Nubank');
  });

  test('ignora entradas de dinheiro, outros apps e textos sem valor', () {
    expect(
      parser.parse(
        notification(
          title: 'Transferência recebida',
          text: 'Você recebeu R\$ 50,00',
        ),
      ),
      isNull,
    );
    expect(parser.parse(notification(packageName: 'com.outro')), isNull);
    expect(parser.parse(notification(text: 'Compra aprovada')), isNull);
  });

  group('Pix recebido', () {
    test('vira rascunho de receita com o nome de quem enviou', () {
      final draft = parser.parse(
        notification(
          packageName: 'com.itau',
          title: 'Pix recebido',
          text: 'Você recebeu R\$ 123,45 de Maria Exemplo, CPF XXX.000.000-XX.',
        ),
      )!;

      expect(draft.isIncome, isTrue);
      expect(draft.bank, Bank.itau);
      expect(draft.amountCents, 12345);
      expect(draft.description, 'Pix de Maria Exemplo');
      expect(draft.date, DateTime(2026, 12, 21));
    });

    test('sem nome usa descrição genérica', () {
      final draft = parser.parse(
        notification(
          packageName: 'com.itau',
          title: 'Pix recebido',
          text: 'Você recebeu R\$ 10,00.',
        ),
      )!;

      expect(draft.description, 'Pix recebido Itaú');
    });

    test('ignora estorno e devolução de Pix', () {
      expect(
        parser.parse(
          notification(
            packageName: 'com.itau',
            title: 'Pix recebido',
            text: 'Estorno de R\$ 10,00 recebido de Loja Exemplo',
          ),
        ),
        isNull,
      );
    });

    test('Pix enviado que cita "recebeu" não vira receita', () {
      final draft = parser.parse(
        notification(
          packageName: 'com.itau',
          title: 'Pix enviado',
          text: 'Você enviou R\$ 20,00 para Fulano, que recebeu em segundos.',
        ),
      );

      expect(draft?.isIncome, isNot(true));
    });

    test('lê o nome em "recebeu um Pix de NOME"', () {
      final draft = parser.parse(
        notification(
          packageName: 'com.itau',
          title: 'Pix recebido',
          text: 'Você recebeu um Pix de R\$ 8,00 de Ciclano Exemplo.',
        ),
      )!;

      expect(draft.description, 'Pix de Ciclano Exemplo');
    });

    test('o rascunho de receita sobrevive ao JSON', () {
      final draft = parser.parse(
        notification(
          packageName: 'com.itau',
          title: 'Pix recebido',
          text: 'Você recebeu R\$ 5,00 de Fulano Exemplo, CPF XXX.',
        ),
      )!;

      expect(PurchaseDraft.fromJson(draft.toJson()), draft);
    });
  });
}
