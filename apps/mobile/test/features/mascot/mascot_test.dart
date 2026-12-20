import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/date/reference_month.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/mascot/mascot_catalog.dart';
import 'package:spendly/features/mascot/mascot_page.dart';
import 'package:spendly/features/mascot/mood_card.dart';
import 'package:spendly/features/mascot/mood_cubit.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../support/fake_api.dart';

const preferences = 'GET /v1/account/preferences';
const mood = 'GET /v1/mood';

Finder semanticsLabel(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
);

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
  });

  Future<void> pump(WidgetTester tester, Widget home) async {
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: MaterialApp(
          theme: SpendlyTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: Scaffold(body: home),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('catálogo', () {
    test('monta o caminho da imagem por personagem, cor e pose', () {
      expect(
        mascotAsset(MascotPreferenceCharacterEnum.MAX, '#F4C56E', 'triste'),
        'assets/mascots/max/soft-yellow/triste.webp',
      );
      expect(
        mascotAsset(
          MascotPreferenceCharacterEnum.PENNY,
          defaultMascotColorHex,
          'feliz',
        ),
        'assets/mascots/penny/lilac/feliz.webp',
      );
    });

    test('cor desconhecida cai em lilás e ignora maiúsculas', () {
      expect(mascotColorFolder('#ef858c'), 'coral');
      expect(mascotColorFolder('#000000'), 'lilac');
    });

    test('cada humor tem uma pose', () {
      expect(moodPose(MoodMoodEnum.VERY_HAPPY), 'comemorando');
      expect(moodPose(MoodMoodEnum.SAD), 'triste');
      expect(couplePose(MoodMoodEnum.SAD), 'preocupado');
    });
  });

  group('escolha do mascote', () {
    testWidgets('sem escolha sugere a Penny lilás e salva a escolha', (
      tester,
    ) async {
      api
        ..on(preferences, (_) => (200, {'incomeTrackingEnabled': false}))
        ..on(
          'PUT /v1/account/preferences',
          (_) => (
            200,
            {
              'incomeTrackingEnabled': false,
              'mascot': {'character': 'MAX', 'color': '#70C6A5'},
            },
          ),
        );
      await pump(tester, const MascotPage());

      await tester.tap(semanticsLabel('Menta'));
      await tester.pump();
      await tester.tap(find.text('Max'));
      await tester.pump();
      await tester.tap(find.text('Salvar mascote'));
      await tester.pumpAndSettle();

      final body = api.requestsTo('PUT /v1/account/preferences').single.data;
      expect(
        body,
        containsPair('mascot', {'character': 'MAX', 'color': '#70C6A5'}),
      );
    });

    testWidgets('mostra o erro quando as preferências não carregam', (
      tester,
    ) async {
      api.offline(preferences);
      await pump(tester, const MascotPage());

      expect(find.textContaining('Sem conexão'), findsOneWidget);
      expect(find.text('Tentar de novo'), findsOneWidget);
    });
  });

  group('humor do mês', () {
    testWidgets('mostra o mascote escolhido na pose do humor', (tester) async {
      final semantics = tester.ensureSemantics();
      api
        ..on(
          preferences,
          (_) => (
            200,
            {
              'incomeTrackingEnabled': false,
              'mascot': {'character': 'MAX', 'color': '#70C6A5'},
            },
          ),
        )
        ..on(
          mood,
          (_) =>
              (200, moodJson(mood: 'WORRIED', message: 'Vamos ficar de olho.')),
        );
      await pump(tester, const MoodCard(month: ReferenceMonth(2026, 12)));

      expect(find.text('Vamos ficar de olho.'), findsOneWidget);
      expect(find.text('Você usou 40% do orçamento.'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Seu mascote, humor preocupado'),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('some quando o humor não carrega', (tester) async {
      api.offline(mood);
      await pump(tester, const MoodCard(month: ReferenceMonth(2026, 12)));

      expect(find.byType(MoodCard), findsOneWidget);
      expect(find.text('Humor do mês'), findsNothing);
    });

    testWidgets(
      'no perfil Casal mostra os dois mascotes sem pedir a preferência',
      (tester) async {
        final semantics = tester.ensureSemantics();
        repository.useProfile('COUPLE');
        api.on(
          mood,
          (_) => (200, moodJson(mood: 'VERY_HAPPY', message: 'Mês ótimo!')),
        );
        await pump(tester, const MoodCard(month: ReferenceMonth(2026, 12)));

        expect(find.text('Humor do casal'), findsOneWidget);
        expect(
          find.bySemanticsLabel('Penny e Max, humor muito feliz'),
          findsOneWidget,
        );
        expect(api.requestsTo(preferences), isEmpty);
        semantics.dispose();
      },
    );
  });

  test('o cubit guarda o humor e o mascote', () async {
    api
      ..on(preferences, (_) => (200, {'incomeTrackingEnabled': false}))
      ..on(mood, (_) => (200, moodJson()));
    final cubit = MoodCubit(repository, const ReferenceMonth(2026, 12));
    await cubit.load();

    expect(cubit.state.loaded, isTrue);
    expect(cubit.state.mood?.mood, MoodMoodEnum.CALM);
    expect(cubit.state.mascot, isNull);
    await cubit.close();
  });
}
