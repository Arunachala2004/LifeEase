import 'package:flutter_test/flutter_test.dart';
import 'package:ems_app/main.dart';

void main() {
  testWidgets('renders the home page', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartHomeApp());

    expect(find.text('Welcome back, Arun'), findsOneWidget);
    expect(find.text('Automation'), findsOneWidget);
  });
}
