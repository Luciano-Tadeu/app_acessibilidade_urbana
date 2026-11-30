import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:nome_do_seu_projeto/features/settings/data/account_repository.dart';
import 'package:nome_do_seu_projeto/features/settings/presentation/pages/delete_account_page.dart';

class _FakeAccountRepository implements AccountRepository {
  int calls = 0;

  @override
  Future<void> deleteAccount() async {
    calls++;
  }
}

void main() {
  testWidgets('a confirmação chama a exclusão da conta', (tester) async {
    final repository = _FakeAccountRepository();

    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Provider<AccountRepository>.value(
          value: repository,
          child: const DeleteAccountPage(),
        ),
      ),
    );

    await tester.tap(
      find.widgetWithText(ElevatedButton, 'Excluir conta e dados'),
    );
    await tester.pump();

    expect(repository.calls, 1);
  });
}
