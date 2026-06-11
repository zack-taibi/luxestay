import 'package:flutter_test/flutter_test.dart';
import 'package:stayease/main.dart';

void main() {
  testWidgets('StayEase app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const StayEaseApp(isLoggedIn: false));
    await tester.pump(const Duration(milliseconds: 100));
    // App should launch without crashing
    expect(tester.takeException(), isNull);
  });
}
