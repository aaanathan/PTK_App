import 'package:flutter_test/flutter_test.dart';
import 'package:ptk_app/main.dart';

void main() {
  testWidgets('App renders onboarding on first launch', (WidgetTester tester) async {
    await tester.pumpWidget(const PtkApp(showOnboarding: true));
    await tester.pump();
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('App renders home screen when onboarding already done', (WidgetTester tester) async {
    await tester.pumpWidget(const PtkApp(showOnboarding: false));
    await tester.pump();
    expect(find.text('PTK — PDF Toolkit'), findsOneWidget);
  });
}
