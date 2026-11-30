import 'package:flutter_test/flutter_test.dart';
import 'package:nome_do_seu_projeto/main.dart';
import 'package:nome_do_seu_projeto/features/settings/presentation/controllers/high_contrast_controller.dart';
import 'package:nome_do_seu_projeto/features/settings/presentation/controllers/text_size_controller.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    final textSizeController = TextSizeController();
    final highContrastController = HighContrastController();
    await tester.pumpWidget(
      UrbInclusivaApp(
        textSizeController: textSizeController,
        highContrastController: highContrastController,
      ),
    );

    expect(find.byType(UrbInclusivaApp), findsOneWidget);
  });
}
