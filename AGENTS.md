# Engineering rules

Use GitHub-hosted runners or Codespaces for development and verification. Never require local tooling. Update architecture decisions and tests with behavior changes.

Only synthetic fixtures may enter Git, logs, screenshots, tests or artifacts. Never commit secrets or keys. Keep the app offline with no analytics, backend, bank connection or production network permission. Block real input until encrypted storage and access controls pass review.

Separate widgets from domain logic. Use Riverpod for injection and Kotlin for Android services. Require formatting, analysis, tests and APK checks. Report actual run URLs and failures.
