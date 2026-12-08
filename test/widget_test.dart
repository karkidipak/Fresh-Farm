import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freshfarm/app.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: FreshFarmApp(),
      ),
    );
    expect(find.text('FreshFarm'), findsWidgets);
    await tester.pumpAndSettle(const Duration(seconds: 4));
  });
}
