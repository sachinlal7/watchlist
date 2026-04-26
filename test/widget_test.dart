import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade/main.dart';

void main() {
  testWidgets('renders watchlist dashboard with reorder guidance', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('My Watchlist'), findsOneWidget);
    expect(find.text('Reorder list is active'), findsOneWidget);
    expect(find.text('RELIANCE'), findsOneWidget);
    expect(find.text('HDFCBANK'), findsOneWidget);
  });

  testWidgets('filters the list when searching by symbol', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'INFY');
    await tester.pumpAndSettle();

    expect(find.text('INFY'), findsOneWidget);
    expect(find.text('RELIANCE'), findsNothing);
  });
}
