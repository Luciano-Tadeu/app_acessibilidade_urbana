import 'package:flutter_test/flutter_test.dart';
import 'package:nome_do_seu_projeto/main.dart';
import 'package:nome_do_seu_projeto/features/settings/presentation/controllers/text_size_controller.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    final textSizeController = TextSizeController();
    await tester.pumpWidget(
      UrbInclusivaApp(textSizeController: textSizeController),
    );

    expect(find.byType(UrbInclusivaApp), findsOneWidget);
  });
}
