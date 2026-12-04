import 'package:flutter_test/flutter_test.dart';
import 'package:work_tracker_mobile/main.dart';

void main() {
  testWidgets('App renders login screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const WorkTrackerApp(initialUserLoggedIn: false));
    expect(find.text('Iniciar Sesión'), findsOneWidget);
  });
}
