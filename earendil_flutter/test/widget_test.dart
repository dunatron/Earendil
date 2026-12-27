import 'package:flutter_test/flutter_test.dart';
import 'package:earendil/main.dart';

void main() {
  testWidgets(
    'Earendil renders transparency explorer, supports person-centric traversal and theme toggle',
    (WidgetTester tester) async {
      await tester.pumpWidget(const EarendilApp());
      await tester.pumpAndSettle();

      expect(find.text('Earendil'), findsOneWidget);
      expect(find.text('Sample Preview Data'), findsOneWidget);
      expect(find.text('Aotearoa Holdings Limited'), findsOneWidget);
      expect(find.text('NZBN 9429000000000'), findsOneWidget);

      // Traverse into a natural person node (Elena Vance) for person-centric view.
      await tester.tap(find.text('Person · Elena Vance'));
      await tester.pumpAndSettle();

      expect(find.text('Person-Centric Transparency Graph'), findsOneWidget);
      expect(find.text('Co-Directors & Shared-Control Connections'), findsOneWidget);
      expect(find.text('[Suppressed]'), findsWidgets);

      // Toggle Light / Dark theme cleanly.
      await tester.tap(find.text('Switch to Light'));
      await tester.pumpAndSettle();
      expect(find.text('Switch to Dark'), findsOneWidget);
    },
  );
}
