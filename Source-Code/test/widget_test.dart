import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('SpareSwap renders browse screen with demo data banner', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SpareSwapApp());
    await tester.pumpAndSettle();

    expect(find.text('SpareSwap'), findsOneWidget);
    expect(find.text('Demo Data'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('OEM Front Brake Disc Rotor Set'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('OEM Front Brake Disc Rotor Set'), findsOneWidget);
  });
}
