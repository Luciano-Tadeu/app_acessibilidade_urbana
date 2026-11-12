import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:app_acessibilidade_urbana/main.dart';
import 'package:app_acessibilidade_urbana/services/occurrence_provider.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => OccurrenceProvider(),
        child: const AcessibilidadeUrbanaApp(),
      ),
    );

    expect(find.byType(AcessibilidadeUrbanaApp), findsOneWidget);
  });
}
