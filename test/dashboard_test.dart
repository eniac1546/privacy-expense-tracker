import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_demo/features/dashboard/spending.dart';
import 'package:pocket_demo/features/dashboard/statement.dart';
import 'package:pocket_demo/main.dart';

void main() {
  test('sum uses exact minor units', () {
    expect(total([]), 0);
    expect(total(sample), 8975);
    expect(usd(5), r'$0.05');
    expect(usd(1800), r'$18.00');
  });

  testWidgets('reviews and imports purchases', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: Pocket()));
    expect(find.text('Upload statements'), findsOneWidget);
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
    await tester.tap(find.text('Upload statements'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Try sample statement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(r'Import 5 · $88.04'));
    await tester.pumpAndSettle();
    expect(find.text(r'$88.04'), findsOneWidget);
    expect(find.text('Entertainment'), findsOneWidget);
  });

  test('handles quoted merchants, signs and credits', () {
    final rows = parseCsv(
      'Description,Amount,Type\r\n"City Rail, West",-8.50,Debit\r\n'
      'Cafe,12,Debit\r\nStore,-10,Credit',
      negative: true,
    );
    expect(rows.single.category, 'Transport');
    expect(total(rows), 850);
    expect(categorize('Uber Eats'), 'Dining');
    expect(categorize('Unknown'), 'Other');
    expect(() => parseCsv('Merchant,Amount\nShop,abc'), throwsFormatException);
  });
}
