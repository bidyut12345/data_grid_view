import 'package:data_grid_view/data_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final List<Map<String, dynamic>> data = List.generate(
    20,
    (i) => {
      "id": i + 1,
      "name": "Row $i",
      "value": i * 100,
    },
  );

  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets("renders header and body cells", (WidgetTester tester) async {
    await tester.pumpWidget(wrap(DataGridView(data: data)));

    expect(find.text("Row 0"), findsOneWidget);
    expect(find.text("id"), findsOneWidget);
    expect(find.text("name"), findsOneWidget);
    expect(find.text("value"), findsOneWidget);
    // Row header numbering starts at 1 ("1" is also shown as the first id cell).
    expect(find.text("1"), findsWidgets);
  });

  testWidgets("empty state when there is no data", (WidgetTester tester) async {
    await tester.pumpWidget(wrap(DataGridView(data: [], emptyMessage: "Nothing here")));

    expect(find.text("Nothing here"), findsOneWidget);
    expect(find.text("Row 0"), findsNothing);
  });

  testWidgets("row tap fires onRowClick", (WidgetTester tester) async {
    int tappedRow = -1;
    await tester.pumpWidget(wrap(DataGridView(
      data: data,
      onRowClick: (rowIndex, row) => tappedRow = rowIndex,
    )));

    await tester.tap(find.text("Row 3"));
    await tester.pumpAndSettle();

    expect(tappedRow, 3);
  });
}

