import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_demo/features/dashboard/spending.dart';
import 'package:pocket_demo/main.dart';

void main() {
  test('sum uses exact minor units', () {
    expect(total([]), 0);
    expect(total(sample), 8975);
    expect(usd(5), r'$0.05');
    expect(usd(1800), r'$18.00');
  });

  testWidgets('shows the demo label, total and expenses', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: Pocket()));
    expect(find.text('Demo data'), findsOneWidget);
    expect(find.text(r'$89.75'), findsOneWidget);
    for (final item in sample) {
      expect(find.text(item.merchant), findsOneWidget);
    }
    await tester.tap(find.text('City Rail'));
    await tester.pumpAndSettle();
    expect(find.text('Transport · June 2026'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Close'), findsNothing);
  });
}
