import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_hub/main.dart';

void main() {
  testWidgets('LaptopHubApp smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LaptopHubApp());

    // Verify app starts up with LoginScreen subtitle.
    expect(find.text('Your Trusted Used Laptop Marketplace'), findsOneWidget);
  });
}
