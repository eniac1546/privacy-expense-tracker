import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'spending.dart';
import 'statement_dialog.dart';

final expensesProvider = StateProvider<List<Expense>>((ref) => sample);

class Dashboard extends ConsumerWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(expensesProvider);
    final period = identical(items, sample) ? 'June 2026' : 'Statement';
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: const Color(0xfff6f7f2),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Pocket'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: FilledButton.icon(
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload statements'),
              onPressed: () async {
                final result = await showDialog<List<Expense>>(
                  context: context,
                  builder: (_) => const StatementDialog(),
                );
                if (result != null && context.mounted) {
                  ref.read(expensesProvider.notifier).state = result;
                }
              },
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xff104c42),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$period · Spent (USD)',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    usd(total(items)),
                    style: theme.displaySmall?.copyWith(
                      color: const Color(0xffd9f99d),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text('Expenses', style: theme.titleLarge),
            for (final item in items)
              ListTile(
                onTap: () => showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  builder: (context) => SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(item.merchant, style: theme.titleLarge),
                          Text('${item.category} · $period'),
                          const SizedBox(height: 16),
                          Text(usd(item.cents), style: theme.headlineMedium),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                contentPadding: EdgeInsets.zero,
                title: Text(item.merchant),
                subtitle: Text(item.category),
                trailing: Text(usd(item.cents), style: theme.titleMedium),
              ),
          ],
        ),
      ),
    );
  }
}
