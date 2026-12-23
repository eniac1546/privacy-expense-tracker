# Pocket · Android preview

An offline Flutter demo using three fictional purchases. No account, permissions setup or developer software needed. Do not use for real finances.

## Try a statement

Select Upload statements → Try sample statement → Import 5. Expect five categories and $88.04. Choose CSV reads a synthetic UTF-8 comma-separated USD file locally (512 KB and 1,000 purchases maximum). Include Description and either Amount or Debit. For signed Amount exports select the checkbox when purchases are negative. Debit takes precedence. Use purchase-only rows. Date columns are ignored. The app skips common credit and payment types but cannot infer every transfer. Review the merchant keyword matches and total before importing. Other means no rule matched.

Each import replaces the visible list. Reloading clears it. No PDF, encrypted storage or duplicate reconciliation yet. Never use real financial data in this development preview.

## Install on your Android phone

1. Sign in to GitHub in your phone browser and open [Android demo runs](https://github.com/eniac1546/privacy-expense-tracker/actions/workflows/android.yml). Request Desktop site if the layout hides controls.
2. Choose a successful main push or manual run from this repository. Check the commit. Scroll to Artifacts and tap **pocket-demo-apk**. If expired after 14 days, use Run workflow on main and wait for green.
3. In Files → Downloads, open pocket-demo-apk.zip, tap Extract and open app-debug.apk from the extracted folder.
4. If prompted, tap Settings and enable Allow from this source for the file manager that opened the APK. Return, tap Install and Open. Keep Play Protect enabled. Stop if device policy blocks installation.
5. In Settings search for Install unknown apps, select the file manager and switch Allow from this source off again. Menu labels vary by phone.
6. Check [TESTING.md](TESTING.md). Each hosted build can use a different temporary debug key. If an update conflicts, uninstall only the previous Pocket demo and retry. Uninstalling erases app data.

[GitHub artifact help](https://docs.github.com/en/actions/managing-workflow-runs/downloading-workflow-artifacts) · [Android installation help](https://support.google.com/android/answer/9457058)

Read [product scope](PRD.md), [architecture](ARCHITECTURE.md), [security](SECURITY.md), [database](DATABASE.md), [roadmap](ROADMAP.md) and [contributor rules](AGENTS.md).
