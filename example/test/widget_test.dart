import 'package:flutter_test/flutter_test.dart';

import 'package:example/main.dart';

void main() {
  testWidgets("demo page shows the grid and responds to row taps", (WidgetTester tester) async {
    await tester.pumpWidget(const DemoApp());

    // Grid renders with the demo data.
    expect(find.text("Alice Johnson"), findsOneWidget);
    expect(find.text("No employees found"), findsNothing);

    // Tapping a row reports it back.
    await tester.tap(find.text("Bob Smith"));
    await tester.pumpAndSettle();
    expect(find.textContaining("Bob Smith"), findsWidgets);

    // Toggling the footer shows the totals row.
    await tester.tap(find.text("Footer"));
    await tester.pumpAndSettle();
    expect(find.text("Total"), findsOneWidget);
  });

  testWidgets("empty state message is shown when there is no data", (WidgetTester tester) async {
    await tester.pumpWidget(const DemoApp());

    await tester.tap(find.text("Show empty state"));
    await tester.pumpAndSettle();

    expect(find.text("No employees found"), findsOneWidget);
    expect(find.text("Alice Johnson"), findsNothing);
  });
}
