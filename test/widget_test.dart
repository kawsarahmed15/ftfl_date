// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:ftfl_birds/main.dart';

void main() {
  testWidgets('FTFL Birds dashboard smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FTFLBirdsApp());

    // Verify that our app header "FTFL Birds" is displayed.
    expect(find.text('FTFL Birds'), findsOneWidget);
    expect(find.text('Explore nature\'s vibrant wonders'), findsOneWidget);
  });
}
