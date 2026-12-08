# Expense Tracker

A local Flutter ledger for 30-day allowance budgets. See [the workflow and accounting rules](docs/architecture.md) and [verification commands](AGENTS.md).

Scaffolded with Flutter 3.47.5 stable and Dart 3.13.4. Run `flutter pub get` and use `flutter run -d chrome` or `flutter run -d linux`. To open the Android runner, use `flutter run -d <android-device-id>`.

For an offline web check, run `flutter build web --no-web-resources-cdn` and serve `build/web` over localhost or HTTPS. The first online visit installs the service worker. Chrome keeps the ledger in site storage for that origin.

The binary SQLite WebAssembly module and worker in `web/` come from the Drift 2.35.4 release. Update them together when updating Drift. The bundled Inter and Quicksand fonts are under the SIL Open Font License. See `assets/fonts/OFL.txt` and `assets/fonts/Quicksand-OFL.txt`.
