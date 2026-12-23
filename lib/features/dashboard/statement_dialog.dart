import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import 'spending.dart';
import 'statement.dart';

class StatementDialog extends StatefulWidget {
  const StatementDialog({super.key});

  @override
  State<StatementDialog> createState() => _StatementDialogState();
}

class _StatementDialogState extends State<StatementDialog> {
  bool negative = false;
  bool busy = false;
  String? error;
  List<Expense> items = [];

  Future<void> read(bool example) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      var text = exampleCsv;
      if (!example) {
        const csv = XTypeGroup(
          label: 'CSV',
          extensions: ['csv'],
          mimeTypes: ['text/csv', 'text/plain', 'application/vnd.ms-excel'],
        );
        final file = await openFile(acceptedTypeGroups: [csv]);
        if (file == null) return;
        if (await file.length() > 524288) {
          throw const FormatException('Choose a CSV up to 512 KB.');
        }
        text = utf8.decode(await file.readAsBytes());
      }
      items = parseCsv(text, negative: !example && negative);
    } on FormatException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Could not read this file. Try a UTF-8 CSV.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final review = items.isNotEmpty;
    return AlertDialog(
      title: Text(review ? 'Review purchases' : 'Upload statements'),
      content: SizedBox(
        width: 400,
        child: review
            ? SizedBox(
                height: 320,
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final item = items[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(item.merchant),
                      subtitle: Text(item.category),
                      trailing: Text(usd(item.cents)),
                    );
                  },
                ),
              )
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Synthetic data only · USD · CSV'),
                    const SizedBox(height: 12),
                    const Text(
                      'Choose a file with Description and Amount or Debit. '
                      'Purchases replace this preview until you reload. '
                      'Use a purchase-only export to exclude transfers.',
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Purchases are negative amounts'),
                      value: negative,
                      onChanged: (v) => setState(() => negative = v!),
                    ),
                    if (error != null)
                      Text(
                        error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    FilledButton.icon(
                      onPressed: busy ? null : () => read(false),
                      icon: const Icon(Icons.folder_open),
                      label: const Text('Choose CSV'),
                    ),
                    TextButton(
                      onPressed: busy ? null : () => read(true),
                      child: const Text('Try sample statement'),
                    ),
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        if (review)
          FilledButton(
            onPressed: () => Navigator.pop(context, items),
            child: Text('Import ${items.length} · ${usd(total(items))}'),
          ),
      ],
    );
  }
}
