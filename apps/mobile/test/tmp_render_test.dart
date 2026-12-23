import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/home/home_shell.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/app/theme/theme_mode_cubit.dart';
import 'package:spendly/app/ui/ui.dart';
import 'package:spendly/core/date/reference_month.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/core/shared_account/shared_account_repository.dart';
import 'package:spendly/features/shared_account/profile_cubit.dart';
import 'package:spendly_api/spendly_api.dart';

import 'support/fake_api.dart';

Future<void> font(String family, String path) async {
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.sublistView(File(path).readAsBytesSync())));
  await loader.load();
}

void main() {
  for (final dark in [true, false]) {
    final name = dark ? 'dark' : 'light';
    testWidgets('render $name', (tester) async {
      await font('Sora', 'assets/fonts/Sora-Variable.ttf');
      await font('Inter', 'assets/fonts/Inter-Variable.ttf');
      final api = FakeApi()
        ..on('GET /v1/incomes', (_) => (200, [incomeJson()]))
        ..on(
          'GET /v1/plans/2026-12',
          (_) => (
            200,
            planJson(
              incomeCents: 800000,
              spendingCeilingCents: 640000,
              groups: [
                groupIndicatorJson(
                  'NEEDS',
                  plannedCents: 400000,
                  usedCents: 0,
                  usedBasisPoints: 0,
                ),
                groupIndicatorJson(
                  'WANTS',
                  basisPoints: 3000,
                  plannedCents: 240000,
                  usedCents: 3550,
                  usedBasisPoints: 147,
                ),
                groupIndicatorJson(
                  'SAVINGS',
                  basisPoints: 2000,
                  plannedCents: 160000,
                  usedCents: 0,
                  usedBasisPoints: 0,
                ),
              ],
            ),
          ),
        )
        ..on('GET /v1/categories', (_) => (200, [categoryJson()]))
        ..on('GET /v1/expenses', (_) => (200, <Object>[]))
        ..on('GET /v1/expenses/daily', (_) => (200, <Object>[]));
      final auth = await signedInRepository(api);
      final expenses = ExpenseRepository(auth);
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: RepositoryProvider.value(
            value: expenses,
            child: MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) => ThemeModeCubit(MemoryThemeModeStore()),
                ),
                BlocProvider(
                  create: (_) =>
                      ProfileCubit(SharedAccountRepository(auth), expenses)
                        ..load(),
                ),
              ],
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: dark ? SpendlyTheme.dark() : SpendlyTheme.light(),
                home: HomeShell(
                  initialMonth: const ReferenceMonth(2026, 12),
                  user: User(
                    (b) => b
                      ..id = '6f1c9a52-1d2b-4b7e-9f1e-0a6c2c1d3e4f'
                      ..name = 'Gildo Cordeiro'
                      ..email = 'g@example.com'
                      ..emailVerified = true,
                  ),
                  onSignOut: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Planejamento'),
        ),
      );
      await tester.pumpAndSettle();
      // ignore: avoid_print
      print(
        'SIZES $name month=${tester.getSize(find.byType(MonthPicker))} '
        'seg=${tester.getSize(find.byType(SegmentedButton<bool>))}',
      );
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2.625);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final b64 = base64Encode(bytes!.buffer.asUint8List());
        // ignore: avoid_print
        print('RENDER-START $name ${b64.length}');
        for (var i = 0; i < b64.length; i += 800) {
          final end = i + 800 > b64.length ? b64.length : i + 800;
          // ignore: avoid_print
          print('RENDER-DATA $name ${b64.substring(i, end)}');
        }
        // ignore: avoid_print
        print('RENDER-END');
      });
    });
  }
}
