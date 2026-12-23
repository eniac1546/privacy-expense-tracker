# Privacy and threat model

This debug preview exposes fictional values to anyone holding the phone. It has no financial storage or input. Encryption, biometrics and release signing are pending. Only use synthetic data. Never attach real statements, screenshots, credentials or notification text to issues.

## Gates before real data

- Lost device or copied files. Use a random SQLCipher database key wrapped by Android Keystore, authenticated unlock, background relock and backup and transfer exclusions. Verify database, journals and temporary files. Fail closed on invalid keys. Explain recovery limits before any destructive reset.
- Leakage. Exclude INTERNET from every shipped variant. Inspect merged APK permissions, dependencies, logs, crash paths and recent-app previews. No analytics, remote AI, exported financial components or implicit sharing.
- Untrusted sources. Require explicit notification access and source selection. Ignore unrelated content and OTPs. Limit file sizes and parser resources, validate values and preview imports. Never store complete card numbers, PINs or security codes.
- Supply chain. Review dependency changes, pin actions by SHA and lock packages before production. Keep signing secrets outside Git and pull requests. Debug packages are disposable.

Report suspected exposure privately to the maintainer with synthetic reproduction steps. Stop distribution, assess scope and revoke affected credentials before resuming.
