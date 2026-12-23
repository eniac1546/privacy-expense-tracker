# Delivery plan

1. Android preview. Require green cloud checks, downloadable debug APK and offline phone smoke test.
2. Secure local ledger. Add SQLCipher, Drift migrations, Keystore and biometric unlock with synthetic fixtures. Verify restart, key loss, backup exclusion and relock on cloud Android devices before enabling real entries.
3. Manual tracking. Add entry, edit, refunds, cards, categories and calendar summaries. Verify currency isolation and period boundaries.
4. Import and reconciliation. Start with CSV, then PDF. Preview malformed rows and ambiguous duplicates. Require idempotent repeat imports.
5. Optional Android capture. Test opt-in, revocation, locked state and synthetic Wallet and bank notifications. Add editable categorization rules.
6. Budgets and analytics. Reconcile every chart with ledger totals. Evaluate on-device models and iOS separately after privacy review.
