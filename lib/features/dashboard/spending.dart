typedef Expense = ({
  DateTime? date,
  String merchant,
  String category,
  int cents,
});

final sample = [
  (
    date: DateTime.utc(2026, 6, 20),
    merchant: 'Juniper Market',
    category: 'Groceries',
    cents: 6240,
  ),
  (
    date: DateTime.utc(2026, 6, 19),
    merchant: 'City Rail',
    category: 'Transport',
    cents: 1800,
  ),
  (
    date: DateTime.utc(2026, 6, 8),
    merchant: 'Willow Cafe',
    category: 'Dining',
    cents: 935,
  ),
];

int total(Iterable<Expense> items) =>
    items.fold(0, (sum, item) => sum + item.cents);

String usd(int cents) {
  final fraction = (cents % 100).toString().padLeft(2, '0');
  return '\$${cents ~/ 100}.$fraction';
}
