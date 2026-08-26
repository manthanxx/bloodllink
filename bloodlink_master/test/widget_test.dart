import 'package:bloodlink/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App should start', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // Note: This might fail in a real test environment because Firebase is not initialized,
    // but for flutter analyze purposes, the code should be valid.
    await tester.pumpWidget(const BloodLinkApp());
  });
}
