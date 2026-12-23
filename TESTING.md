# Verification

GitHub Actions → Android demo → Run workflow → main. Pushes and pull requests also trigger verification. Inspect the verify job for SDK setup, host generation, Dart formatting, Flutter analysis, unit and widget tests, debug assembly, signature and permission inspection. Only successful non-PR builds publish the APK. A skipped step is unverified.

The unit test checks empty and populated sums and cent padding. The widget test checks the demo label, total and all merchant names. Artifact checks reject INTERNET. These checks do not establish runtime behavior.

## Manual phone checklist

1. Follow [installation](README.md). Enable airplane mode before opening the app.
2. Confirm Pocket and Demo data appear without account or permission prompts.
3. Verify June 2026 USD 89.75 from Juniper Market 62.40, City Rail 18.00 and Willow Cafe 9.35.
4. Rotate, increase text size and scroll. Check for clipping. Force stop and reopen offline. Expect identical amounts and no setup.
5. Record commit, Android version, model, expected and actual results. Use synthetic screenshots only. Restore device settings.

Before release add emulator startup, release permission checks, encrypted migration, locked-state and malformed input tests.
