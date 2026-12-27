import 'package:earendil/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Earendil transparency explorer renders and toggles theme', (
    tester,
  ) async {
    await tester.pumpWidget(const EarendilApp(disableAutoLoad: true));
    await tester.pumpAndSettle();

    expect(find.text('Earendil'), findsOneWidget);
    expect(find.text('Entity Dossier & Provenance'), findsOneWidget);
    expect(find.text('Ownership & People Transparency Graph'), findsOneWidget);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(find.text('Dark'), findsOneWidget);
  });
}
