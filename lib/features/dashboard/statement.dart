import 'package:csv/csv.dart';

import 'spending.dart';

const exampleCsv = '''Date,Description,Amount
2026-06-01,Juniper Market,42.15
2026-06-02,City Rail,8.50
2026-06-03,Willow Cafe,12.00
2026-06-04,Streamflix,9.99
2026-06-05,North Pharmacy,15.40''';

const rules = {
  'Groceries': 'market|supermarket|grocery|groceries|aldi|kroger|whole foods',
  'Dining': 'restaurant|cafe|coffee|pizza|starbucks|doordash|uber eats',
  'Transport': 'rail|train|metro|uber|lyft|taxi|fuel|gas station|parking',
  'Health': 'pharmacy|hospital|clinic|dental|doctor',
  'Entertainment': 'cinema|netflix|spotify|streamflix|theater',
  'Utilities': 'electric|water bill|internet|utility',
  'Shopping': 'amazon|target|walmart|clothing',
};

String categorize(String merchant) {
  for (final rule in rules.entries) {
    final pattern = RegExp('\\b(${rule.value})\\b', caseSensitive: false);
    if (pattern.hasMatch(merchant)) return rule.key;
  }
  return 'Other';
}

List<Expense> parseCsv(String input, {bool negative = false}) {
  final text = input.replaceAll(RegExp(r'\r\n?'), '\n').trim();
  if (text.isEmpty || text.length > 524288) {
    throw const FormatException('Choose a nonempty CSV up to 512 KB.');
  }
  final rows = const CsvToListConverter(
    shouldParseNumbers: false,
    allowInvalid: false,
    eol: '\n',
  ).convert(text);
  final headers = rows.first.map((v) => '$v'.trim().toLowerCase()).toList();
  int find(List<String> names) => headers.indexWhere(names.contains);
  final name = find(['description', 'merchant', 'payee', 'details']);
  final debit = find(['debit', 'withdrawal', 'debit amount']);
  final amount = debit >= 0 ? debit : find(['amount', 'transaction amount']);
  final type = find(['type', 'transaction type']);
  if (name < 0 || amount < 0 || rows.length > 1001) {
    throw const FormatException('Use Description and Amount, up to 1000 rows.');
  }
  final items = <Expense>[];
  for (final (index, row) in rows.skip(1).indexed) {
    Never bad() => throw FormatException('Check CSV row ${index + 2}.');
    if (row.every((v) => '$v'.trim().isEmpty)) continue;
    if (row.length != headers.length) bad();
    final kind = type < 0 ? '' : '${row[type]}'.trim().toLowerCase();
    if (['credit', 'refund', 'payment', 'deposit', 'transfer'].contains(kind)) {
      continue;
    }
    final merchant = '${row[name]}'.trim();
    final raw = '${row[amount]}'.trim().replaceAll(r'$', '');
    if (debit >= 0 && raw.isEmpty) continue;
    final value = RegExp(
      r'^([+-]?)(\d{1,9}|\d{1,3}(?:,\d{3}){1,2})(?:\.(\d{1,2}))?$',
    ).firstMatch(raw);
    if (value == null || merchant.isEmpty || merchant.length > 160) bad();
    if (debit < 0 && (value[1] == '-') != negative) continue;
    final units = int.parse(value[2]!.replaceAll(',', ''));
    final cents = units * 100 + int.parse((value[3] ?? '').padRight(2, '0'));
    if (cents == 0) continue;
    items.add((
      date: null,
      merchant: merchant,
      category: categorize(merchant),
      cents: cents,
    ));
  }
  if (items.isEmpty) {
    throw const FormatException('No purchases. Check the amount sign.');
  }
  return items;
}
