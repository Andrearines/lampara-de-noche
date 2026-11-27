import 'package:flutter_test/flutter_test.dart';
import 'package:lampara_de_noche/main.dart';

void main() {
  testWidgets('NightLampApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const NightLampApp());
    // Verify that the title or key elements load
    expect(find.byType(NightLampApp), findsOneWidget);
  });
}
