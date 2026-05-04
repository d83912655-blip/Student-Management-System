import 'package:flutter_test/flutter_test.dart';

import 'package:student_registration_app/main.dart';

void main() {
  testWidgets('Login screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const StudentApp());
    await tester.pump();
    expect(find.text('Sign in'), findsOneWidget);
  });
}
