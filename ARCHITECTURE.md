# Architecture decisions

Flutter owns navigation and rendering. lib/main.dart creates the Riverpod scope. The dashboard watches expensesProvider and derives the total from immutable records in spending.dart. This keeps calculation tests independent of Flutter. Replace the fixture provider with a repository stream when persistence starts.

## Android host

On a fresh cloud checkout, tool/bootstrap.sh generates the Kotlin Android host from Flutter 3.35.7 in a temporary directory and copies missing host files only. This avoids committing generated wrapper binaries. Version native overrides under android/ before adding integrations. Bootstrap replaces debug and profile manifests to remove networking. The app ID is dev.pocket.pocket_demo. Keep a separate production ID and signing process. Dependency resolution still needs a reviewed lockfile before real data.

## Planned boundaries

Feature widgets consume Riverpod controllers. Controllers use Dart repository interfaces backed by Drift. Keep SQLite and key operations out of widgets. Kotlin NotificationListenerService will filter opted-in packages, discard raw content after parsing and pass typed, minimal events through a platform adapter. Drop events while locked until a secure queue is designed. Route manual, statement and notification candidates through the same validation and reconciliation logic.

iOS can reuse domain logic, import and presentation with native key protection. Do not assume Android notification access on iOS.
