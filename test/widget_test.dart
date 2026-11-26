
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/main.dart';

void main() {
  testWidgets('Number Guessing Game loads', (WidgetTester tester) async {
    await tester.pumpWidget(const NumberGuessingApp());

    expect(find.text('Number'), findsOneWidget);
    expect(find.text('Guessing Game'), findsOneWidget);
    expect(find.text('Play Game'), findsOneWidget);
  });
}
