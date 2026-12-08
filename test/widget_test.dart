
import 'package:flutter_test/flutter_test.dart';
import 'package:color_match_rush/app/app.dart';

void main() {
  testWidgets(
    'Color Match Rush app starts successfully',
    (WidgetTester tester) async {
      await tester.pumpWidget(const ColorMatchRushApp());

      // Splash screen ka 3-second timer complete karo.
      await tester.pump(const Duration(seconds: 3));

      // Timer callback ke baad next frame render karo.
      await tester.pump();

      expect(find.byType(ColorMatchRushApp), findsOneWidget);
    },
  );
}
