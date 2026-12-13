import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/home/home_shell.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/date/reference_month.dart';

extension on WidgetTester {
  Future<void> pumpShell() => pumpWidget(
    MaterialApp(
      theme: SpendlyTheme.light(),
      home: const HomeShell(initialMonth: ReferenceMonth(2026, 12)),
    ),
  );

  Future<void> tapTab(String label) async {
    await tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await pumpAndSettle();
  }
}

Finder appBarTitle(String title) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(title));

void main() {
  testWidgets('tem três abas na ordem da spec, com Resumo selecionado', (
    tester,
  ) async {
    await tester.pumpShell();

    final labels = tester
        .widgetList<NavigationDestination>(find.byType(NavigationDestination))
        .map((destination) => destination.label);
    expect(labels, ['Tarefas', 'Resumo', 'Planilha']);

    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, HomeDestination.summary.index);
    expect(appBarTitle('Resumo'), findsOneWidget);
  });

  testWidgets('troca de tela ao tocar nas abas', (tester) async {
    await tester.pumpShell();

    await tester.tapTab('Tarefas');
    expect(appBarTitle('Tarefas'), findsOneWidget);

    await tester.tapTab('Planilha');
    expect(appBarTitle('Planilha'), findsOneWidget);

    await tester.tapTab('Resumo');
    expect(appBarTitle('Resumo'), findsOneWidget);
  });

  testWidgets('leva o mês escolhido para as telas', (tester) async {
    await tester.pumpShell();

    await tester.tap(find.byTooltip('Próximo mês'));
    await tester.pump();
    expect(find.text('jan. 2027'), findsOneWidget);

    await tester.tapTab('Planilha');
    expect(find.textContaining('despesas de Janeiro de 2027'), findsOneWidget);
  });

  testWidgets('título e mês cabem inteiros numa tela de 360dp', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpShell();

    for (final destination in HomeDestination.values) {
      await tester.tapTab(destination.label);
      for (final text in [destination.label, 'dez. 2026']) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(of: find.byType(AppBar), matching: find.text(text)),
        );
        expect(
          paragraph.getMaxIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(paragraph.size.width),
          reason: '"$text" foi cortado na aba ${destination.label}',
        );
      }
    }
    expect(tester.takeException(), isNull);
  });
}
