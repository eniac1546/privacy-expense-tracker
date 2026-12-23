import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'spending.dart';
import 'statement_dialog.dart';
import 'visuals.dart';

final expensesProvider = StateProvider<List<Expense>>((ref) => sample);
const pages = ['Dashboard', 'Transactions', 'Budgets', 'Imports', 'Settings'];
const icons = [
  Icons.home_rounded,
  Icons.format_list_bulleted_rounded,
  Icons.track_changes,
  Icons.file_upload_outlined,
  Icons.settings_outlined,
];
const periods = ['Daily', 'Weekly', 'Monthly', 'Yearly'];
const months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String dateText(DateTime d) => '${months[d.month - 1]} ${d.day}, ${d.year}';
DateTime begin(DateTime d, int mode) => switch (mode) {
  0 => d,
  1 => d.subtract(Duration(days: d.weekday - 1)),
  2 => DateTime.utc(d.year, d.month),
  _ => DateTime.utc(d.year),
};
DateTime move(DateTime d, int mode, int n) => switch (mode) {
  0 => d.add(Duration(days: n)),
  1 => d.add(Duration(days: 7 * n)),
  2 => DateTime.utc(d.year, d.month + n),
  _ => DateTime.utc(d.year + n),
};
List<Expense> range(List<Expense> all, DateTime focus, int mode) {
  final start = begin(focus, mode), end = move(start, mode, 1);
  return all
      .where(
        (e) =>
            e.date != null && !e.date!.isBefore(start) && e.date!.isBefore(end),
      )
      .toList();
}

class Dashboard extends ConsumerStatefulWidget {
  const Dashboard({super.key});
  @override
  ConsumerState<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends ConsumerState<Dashboard> {
  int tab = 0, mode = 2, budget = 12000;
  DateTime focus = DateTime.utc(2026, 6, 20);
  String filter = 'All', query = '';
  bool hidden = false;
  String money(int n) => hidden ? '••••' : usd(n);
  void go(int index, {String category = 'All'}) => setState(() {
    tab = index;
    filter = category;
    query = '';
  });
  Future<void> upload() async {
    final result = await showDialog<List<Expense>>(
      context: context,
      builder: (_) => const StatementDialog(),
    );
    if (result == null || !mounted) return;
    ref.read(expensesProvider.notifier).state = result;
    go(0);
  }

  Future<void> editBudget() async {
    String amount = '';
    final value = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Spending limit'),
        content: TextField(
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Whole US dollars',
            hintText: '120',
          ),
          onChanged: (v) => amount = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final n = int.tryParse(amount);
              if (n != null && n > 0 && n <= 99999999) {
                Navigator.pop(ctx, n * 100);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Enter 1 to 99999999 dollars')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (value != null && mounted) setState(() => budget = value);
  }

  Widget header(String title, {VoidCallback? action}) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      if (action != null)
        TextButton(onPressed: action, child: const Text('View all  →')),
    ],
  );
  Widget bar(double value) => LinearProgressIndicator(
    value: value.clamp(0, 1),
    minHeight: 12,
    borderRadius: BorderRadius.circular(10),
    backgroundColor: Colors.white12,
    color: value > 1 ? Colors.orange : green,
  );
  Widget entry(Expense e) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: badge(symbol(e.category), switch (e.category) {
      'Dining' => palette[2],
      'Transport' => palette[4],
      _ => green,
    }),
    title: Text(
      e.merchant,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontWeight: FontWeight.w600),
    ),
    subtitle: Text(e.category, style: const TextStyle(color: muted)),
    trailing: Text(
      '-${money(e.cents)}',
      style: const TextStyle(fontWeight: FontWeight.bold),
    ),
    onTap: () => showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(e.merchant),
        content: Text(
          '${e.category} · ${e.date == null ? 'Statement' : dateText(e.date!)}\n${money(e.cents)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    ),
  );
  Widget summary(String label, IconData icon, int value) => Expanded(
    child: card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            child: Row(
              children: [
                Icon(icon, color: green, size: 17),
                const SizedBox(width: 5),
                Text(label, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 9),
          FittedBox(
            child: Text(
              money(value),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(expensesProvider);
    final demo = identical(all, sample);
    final items = demo ? range(all, focus, mode) : all;
    final spent = total(items), ratio = spent / budget;
    final groups = <String, int>{};
    for (final e in items) {
      groups.update(e.category, (v) => v + e.cents, ifAbsent: () => e.cents);
    }
    final cats = groups.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final selected = items
        .where(
          (e) =>
              (filter == 'All' || filter == e.category) &&
              e.merchant.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
    final period = demo
        ? switch (mode) {
            0 => dateText(focus),
            1 => 'Week of ${dateText(begin(focus, 1))}',
            2 => '${months[focus.month - 1]} ${focus.year}',
            _ => '${focus.year}',
          }
        : 'Full statement';
    final percent = '${(ratio * 100).toStringAsFixed(1)}%';
    final left =
        '${money((budget - spent).abs())} ${spent > budget ? 'over' : 'left'}';
    final budgetCard = card(
      Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Budget progress',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
              ),
              Flexible(
                child: FittedBox(
                  child: Text('${money(spent)} / ${money(budget)}'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          bar(ratio),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '$percent used  ·  $left',
              style: const TextStyle(color: muted),
            ),
          ),
        ],
      ),
    );
    return Scaffold(
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Colors.white12)),
          ),
          child: Row(
            children: [
              for (final (i, label) in pages.indexed)
                Expanded(
                  child: InkWell(
                    onTap: () => go(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 2,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icons[i], color: tab == i ? green : muted),
                          const SizedBox(height: 5),
                          FittedBox(
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: 12,
                                color: tab == i ? green : Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              key: ValueKey(tab),
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
              children: [
                Row(
                  children: [
                    if (tab == 0) ...[
                      badge(Icons.account_balance_wallet_rounded),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tab == 0 ? 'Expense Tracker' : pages[tab],
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            demo
                                ? 'Synthetic data  ·  On device'
                                : 'Statement  ·  Session only',
                            style: const TextStyle(color: muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    if (tab == 0)
                      IconButton.filledTonal(
                        tooltip: 'Upload statements',
                        onPressed: upload,
                        icon: const Icon(Icons.upload_file, color: green),
                      ),
                    if (tab == 2)
                      IconButton.filled(
                        tooltip: 'Edit limit',
                        onPressed: editBudget,
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    if (tab == 0)
                      IconButton(
                        tooltip: 'Hide amounts',
                        onPressed: () => setState(() => hidden = !hidden),
                        icon: Icon(
                          hidden
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: green,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                if (tab <= 2) ...[
                  if (demo && tab == 0)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: panel,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          for (final (i, label) in periods.indexed)
                            Expanded(
                              child: Material(
                                color: mode == i ? green : Colors.transparent,
                                borderRadius: BorderRadius.circular(22),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(22),
                                  onTap: () => setState(() => mode = i),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 11,
                                    ),
                                    child: Center(
                                      child: Text(
                                        label,
                                        style: TextStyle(
                                          color: mode == i ? ink : Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  Row(
                    children: [
                      if (demo && tab == 0)
                        IconButton(
                          onPressed: () =>
                              setState(() => focus = move(focus, mode, -1)),
                          icon: const Icon(Icons.chevron_left),
                        ),
                      Expanded(
                        child: Center(
                          child: Text(
                            period,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 17,
                            ),
                          ),
                        ),
                      ),
                      if (demo && tab == 0) ...[
                        IconButton(
                          onPressed: () =>
                              setState(() => focus = move(focus, mode, 1)),
                          icon: const Icon(Icons.chevron_right),
                        ),
                        IconButton(
                          tooltip: 'Reset demo date',
                          onPressed: () =>
                              setState(() => focus = DateTime.utc(2026, 6, 20)),
                          icon: const Icon(Icons.calendar_month_outlined),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                if (tab == 0) ...[
                  card(
                    Stack(
                      children: [
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: CustomPaint(
                            size: Size(
                              MediaQuery.sizeOf(context).width < 420 ? 82 : 144,
                              76,
                            ),
                            painter: Trend(
                              items.reversed.map((e) => e.cents).toList(),
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total spending',
                              style: TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 6),
                            FractionallySizedBox(
                              widthFactor: .66,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  money(spent),
                                  style: const TextStyle(
                                    fontSize: 37,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${items.length} purchases · USD',
                              style: const TextStyle(color: green),
                            ),
                          ],
                        ),
                      ],
                    ),
                    hero: true,
                  ),
                  if (demo)
                    Row(
                      children: [
                        summary(
                          'Day',
                          Icons.today,
                          total(range(all, focus, 0)),
                        ),
                        const SizedBox(width: 8),
                        summary(
                          'Week',
                          Icons.bar_chart,
                          total(range(all, focus, 1)),
                        ),
                        const SizedBox(width: 8),
                        summary(
                          'Year',
                          Icons.layers,
                          total(range(all, focus, 3)),
                        ),
                      ],
                    ),
                  budgetCard,
                  if (cats.isNotEmpty)
                    card(
                      Column(
                        children: [
                          header('Spending by category', action: () => go(1)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                flex: 4,
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: CustomPaint(
                                    painter: Ring([
                                      for (final c in cats) c.value / spent,
                                    ]),
                                    child: Center(
                                      child: FractionallySizedBox(
                                        widthFactor: .62,
                                        child: FittedBox(
                                          child: Text(
                                            money(spent),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                flex: 7,
                                child: Column(
                                  children: [
                                    for (final (i, c) in cats.indexed)
                                      InkWell(
                                        onTap: () => go(1, category: c.key),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 7,
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.circle,
                                                size: 11,
                                                color:
                                                    palette[i % palette.length],
                                              ),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: Text(
                                                  c.key,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                '${(100 * c.value / spent).toStringAsFixed(1)}%',
                                                style: const TextStyle(
                                                  color: muted,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  card(
                    Column(
                      children: [
                        header('Recent transactions', action: () => go(1)),
                        if (items.isEmpty)
                          const Text('No purchases in this period'),
                        ...items.take(3).map(entry),
                      ],
                    ),
                  ),
                ],
                if (tab == 1) ...[
                  TextField(
                    onChanged: (v) => setState(() => query = v),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search purchases',
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final c in ['All', ...groups.keys])
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(c),
                              selected: filter == c,
                              onSelected: (_) => setState(() => filter = c),
                            ),
                          ),
                      ],
                    ),
                  ),
                  card(
                    Text(
                      '${selected.length} purchases   ·   ${money(total(selected))}',
                    ),
                  ),
                  ...selected.map(entry),
                ],
                if (tab == 2) ...[
                  card(
                    Row(
                      children: [
                        SizedBox.square(
                          dimension: 100,
                          child: CustomPaint(
                            painter: Ring([ratio.clamp(0, 1)], [green]),
                            child: Center(
                              child: FittedBox(child: Text(percent)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Spending limit'),
                              Text(
                                money(budget),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text('Spent  ${money(spent)}'),
                              Text(left, style: const TextStyle(color: green)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: editBudget,
                    child: const Text('Edit spending limit'),
                  ),
                  const Text(
                    'One preview limit across all periods. Changes reset on reload.',
                    style: TextStyle(color: muted),
                  ),
                  const SizedBox(height: 16),
                  for (final c in cats)
                    card(
                      Column(
                        children: [
                          Row(
                            children: [
                              badge(symbol(c.key)),
                              const SizedBox(width: 10),
                              Expanded(child: Text(c.key)),
                              Text(money(c.value)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          bar(c.value / budget),
                        ],
                      ),
                    ),
                ],
                if (tab == 3) ...[
                  card(
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: badge(Icons.description_outlined),
                      title: const Text('Upload statements'),
                      subtitle: const Text(
                        'CSV · Synthetic USD purchases only',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: upload,
                    ),
                  ),
                  header('Current session'),
                  const SizedBox(height: 10),
                  card(
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: badge(Icons.receipt_long),
                      title: Text(
                        demo ? 'Demo purchases' : 'Imported statement',
                      ),
                      subtitle: Text(
                        '${all.length} purchases · ${money(total(all))}',
                      ),
                      trailing: const Icon(Icons.check_circle, color: green),
                      onTap: () => go(1),
                    ),
                  ),
                  const Text(
                    'Imports replace the current preview and clear on reload.',
                    style: TextStyle(color: muted),
                  ),
                ],
                if (tab == 4) ...[
                  card(
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: badge(Icons.shield_outlined),
                      title: const Text('Privacy first'),
                      subtitle: const Text(
                        'Session only · No bank connection. Use synthetic data until encrypted storage is ready.',
                      ),
                    ),
                    hero: true,
                  ),
                  card(
                    Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Hide dashboard amounts'),
                          value: hidden,
                          onChanged: (v) => setState(() => hidden = v),
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: badge(Icons.category_outlined),
                          title: const Text('Categories'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => go(1),
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: badge(Icons.restart_alt),
                          title: const Text('Restore demo purchases'),
                          subtitle: const Text(
                            'Clears this session’s statement',
                          ),
                          onTap: () {
                            ref.read(expensesProvider.notifier).state = sample;
                            mode = 2;
                            focus = DateTime.utc(2026, 6, 20);
                            go(0);
                          },
                        ),
                        const ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.info_outline),
                          title: Text('Expense Tracker'),
                          subtitle: Text(
                            'Preview · Biometrics and notification capture are planned.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
