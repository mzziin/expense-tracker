# Expense Tracker

Build a personal, offline-first Flutter app for a student whose allowance arrives on irregular dates. A user should be able to open the dashboard, see what is left for today, and record a purchase in a few taps.

## Product scope

1. **Start a budget when the allowance arrives.** The local start date is day 1. Choose a positive whole-number duration in days, defaulting to 30. The inclusive end is `startDate + (durationDays - 1) calendar days`. A top-up adds funds to the active period on the day received. Starting fresh creates a separate period with a user-defined name. Editing the name or duration keeps the period ID and history. A shorter duration must still cover every assigned entry.
2. **Set aside fixed costs once at setup.** Rent and other named fixed bills are optional. With ₹8,000 received and ₹2,000 set aside for Rent, the spendable pool opens at ₹6,000. All of it is available for daily spending.
3. **Show Today’s Remaining Budget.** In the example, day 1 opens at ₹200. Charge each everyday purchase in full to its entered day, then spread the remaining pool across the days still to come. Use integer paise for all arithmetic.
4. **Log a purchase with an amount, tag and optional note.** Food, Miscellaneous and custom expense tags all draw from the same pool. Add custom categories from the dashboard heading or the entry sheet. Support past and present entries, category filtering, date lookup, editing, and deletion with Undo. Enforce the timestamp limit in both the picker and the domain.
5. **Log Savings when money is transferred.** The global Savings wallet survives period changes and deletion. Returns go only to a currently active budget at the time of transfer. Direct withdrawals work without an active budget. Each manual transfer increases the saved total, reduces spendable funds once and recalculates the allowance from the transfer date onward.
6. **Delete a budget and its history.** Require confirmation before permanently deleting the period, its purchases, top-ups and fixed costs. Preserve wallet history. Preview keeping Savings or deducting net contributions (contributions minus returns to that period, floored at zero), capped at the wallet balance with explicit reset confirmation. Use its budget ID so other budgets and unassigned purchases stay in the ledger.

Use [the accounting formulas and acceptance example](docs/architecture.md#rolling-daily-budget) when implementing these rules. Android, Linux and Chrome must support the core flows offline, including reopening the web app after its first successful online load.

## Interaction and visual standards

- Use a cool off-white background, flat pastel blue and lavender cards, and dark ink. Use rounded Quicksand typography, 20–24 px card radii, and circular icon containers. Give the daily balance the largest type. Show spendable funds and days left beside it. Use Inter tabular figures and Indian digit grouping for money.
- Use dark ink for positive progress on blue and emerald for Savings. Use deep amber as the daily budget runs low and coral-red for overspending. Pair progress bars with amounts or text such as “₹150 over”. Keep an exact zero distinguishable from a deficit.
- Place a Bento summary over two columns of category cards. Allow one column when large text or a narrow window needs it. Below the cards, use a horizontal date-pill strip, compact date-picker dialog and daily list. Keep selection and scroll position through a save.
- Keep Add expense within thumb reach. Open an amount-first bottom sheet with a native decimal amount field, category chips and a visible Save action. Keep the note optional and expose the date and time in Details. Support hardware digits, Backspace, Enter, keyboard focus and screen-reader labels on desktop and mobile.
- Target under three seconds from tapping Add to saving a familiar amount with the category already selected. A tap should give immediate feedback. Use shared motion timings for navigation, overlays and expanding details. Keep Material press feedback and update amount input, errors and balances immediately. Resize text-entry overlays directly with keyboard insets. Open the native keyboard after the sheet finishes entering. Respect reduced motion and retain the draft on a failed write. Close the sheet on a successful local commit.

## Engineering workflow

- Get approval on this spec and the architecture document before scaffolding. Use atomic Conventional Commits, with one reviewable change per commit.
- Use the latest stable Flutter SDK at scaffold time and record the version used. Keep accounting in pure Dart. Wire Riverpod, go_router and the Drift repository at the app boundary. Prefer one ledger feature and small functions over wrappers around every repository call.
- Change the spec alongside behavior changes. Keep unrelated starter files and platform changes out of focused commits.

## Verification

After scaffolding, run these from the repository root. Run generation after changing Drift tables or queries.

```sh
flutter --version
flutter pub get
dart run build_runner build
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
flutter build apk --debug
flutter build linux
```

Use `flutter run -d chrome`, `flutter run -d linux` and `flutter run -d <android-device-id>` for interaction checks. On each target, start a budget, top it up, record a Food purchase and a Savings contribution, then check both balances. Backdate an entry, delete and undo it, then reopen and check the ledger. In Chrome, additionally load the release web build from localhost, disconnect the network, reload, add an entry and reload again. Verify both the app shell and saved data are available.

Use the architecture document’s worked example as a domain acceptance test. Check that a setup retry charges Rent once, a custom tag spends from the same pool as Food, and a backdated Savings transfer changes allowances from its date onward. Cover paise remainders on the final day, deficits, top-ups, early restart, month/year boundaries, midnight/resume and future timestamps on create and edit. Check quick-add timing with a preselected category and a three-digit purchase, plus large text, reduced motion and keyboard entry. Record the targets exercised.
