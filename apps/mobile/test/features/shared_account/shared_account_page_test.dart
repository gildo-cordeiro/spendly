import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/shared_account/shared_account_repository.dart';
import 'package:spendly/features/shared_account/shared_account_page.dart';

import '../../support/fake_api.dart';
import 'shared_account_cubits_test.dart' show accountJson, invitationJson;

const account = 'GET /v1/shared-account';
const invitations = 'GET /v1/shared-account/invitations';

void main() {
  late FakeApi api;
  late SharedAccountRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = SharedAccountRepository(await signedInRepository(api));
  });

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: MaterialApp(
          theme: SpendlyTheme.light(),
          home: const SharedAccountPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('oferece convidar quando há vaga no casal', (tester) async {
    api
      ..on(account, (_) => (200, accountJson()))
      ..on(invitations, (_) => (200, <Object>[]));

    await pumpPage(tester);

    expect(find.text('Convidar por e-mail'), findsOneWidget);
  });

  testWidgets('não oferece convidar com convite pendente', (tester) async {
    api
      ..on(account, (_) => (200, accountJson()))
      ..on(invitations, (_) => (200, [invitationJson('PENDING')]));

    await pumpPage(tester);

    expect(find.text('Convite pendente'), findsOneWidget);
    expect(find.text('Convidar por e-mail'), findsNothing);
  });
}
