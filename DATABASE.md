# Local data design

The preview has no database. Expenses are positive integer USD cents. The display helper accepts nonnegative amounts only.

## Proposed Drift schema

| Table | Fields and constraints |
| --- | --- |
| cards | id, alias, credit or debit, optional last four digits |
| categories | id, unique name |
| transactions | id, occurred UTC, original local date, currency, positive minor units, expense or refund, merchant, nullable card and category references |
| observations | id, source, source identifier, nullable transaction reference, review state |
| budgets | id, category, currency, inclusive start and exclusive end, positive limit |

Enable foreign keys. Index local date and currency, plus card and date. Sum confirmed transactions once per currency. Use calendar boundaries in the chosen local zone. Refunds subtract from spending. Never sum raw observations.

Enforce uniqueness on source and stable source identifier when available. Similar merchant, amount and time only suggest matches. Preserve separate purchases unless confirmed. Link observations and update the ledger atomically. Store no raw statements.

Open SQLCipher before Drift migrations. Version migrations, test upgrades and rollback on synthetic snapshots, and refuse plaintext fallback or silent recreation.
