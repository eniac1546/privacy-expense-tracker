typedef Expense = ({String merchant, String category, int cents});

const sample = [
  (merchant: 'Juniper Market', category: 'Groceries', cents: 6240),
  (merchant: 'City Rail', category: 'Transport', cents: 1800),
  (merchant: 'Willow Cafe', category: 'Dining', cents: 935),
];

int total(Iterable<Expense> items) =>
    items.fold(0, (sum, item) => sum + item.cents);

String usd(int cents) {
  final fraction = (cents % 100).toString().padLeft(2, '0');
  return '\$${cents ~/ 100}.$fraction';
}
