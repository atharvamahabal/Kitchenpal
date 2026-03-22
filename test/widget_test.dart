// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:kitchenpal/main.dart';

void main() {
  testWidgets('Shows onboarding and enters app shell', (
    WidgetTester tester,
  ) async {
    final state = KitchenPalAppState(store: MemoryStore());
    await state.load();
    await tester.pumpWidget(KitchenPalApp(state: state));

    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Pantry'), findsNothing);

    await tester.tap(find.text('Get Started'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Pantry'), findsOneWidget);
    expect(find.text('Your Pantry'), findsOneWidget);
  });
}
