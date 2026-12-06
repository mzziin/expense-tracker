# Expense Tracker

Build a personal, offline-first Flutter app for a student whose allowance arrives on irregular dates. A user should be able to open the dashboard, see what is left for today, and record a purchase in a few taps.

## Product scope

- Start each INR budget on the local date it is added. Day 1 is the start date and day 30 is 29 calendar days later. A top-up increases the active budget and keeps its end date. Starting fresh creates a separate 30-day budget.
- Support Rent, Food, Miscellaneous, Savings and custom spending categories. Allow unallocated funds and overspending. The Savings target tracks a goal. Only a manually logged contribution debits spendable funds.
- Show the overall remaining balance alongside a separately labeled daily allowance for Food and Miscellaneous. Pace their combined allocations across the remaining days. Charge each purchase to its entry date and immediately recompute subsequent days. Rent, other fixed expenses and manual Savings contributions reduce the overall balance while preserving the Food/Miscellaneous allowance. Use integer paise throughout (₹1 = 100 paise). See the [formulas and worked example](docs/architecture.md#food-and-miscellaneous-daily-allowance).
- Allow logging and editing for past and present local dates and times. Disable future selections and enforce the same limit in domain validation on save. Support notes, payment mode, editing, deletion with Undo, category filtering and daily totals.
- Run locally on Android, Linux and Chrome. The core flows must work offline, including reopening the web app after its first successful online load.

## Interaction and visual standards

- Use opaque layered charcoal surfaces, 20–24 px card radii and subtle tonal edges. Give the period balance the largest type and today's allowance a distinct, persistent label. Use tabular figures and Indian digit grouping for money.
- Use emerald for positive remaining balances and Savings, amber as a spending limit approaches and muted coral for overspending. Pair progress bars with amounts or text such as “₹150 over”. Keep an exact zero distinguishable from a deficit.
- Place a Bento summary over two columns of category cards. Allow one column when large text or a narrow window needs it. Below the cards, use a horizontal date-pill strip, compact date-picker dialog and daily list. Keep selection and scroll position through a save.
- Keep Add expense within thumb reach. Open an amount-first bottom sheet with a custom numpad, category chips and a visible Save action. Put optional fields behind Details. Support hardware digits, Backspace, Enter, keyboard focus and screen-reader labels on desktop and mobile.
- Target under three seconds from tapping Add to saving a familiar amount with the category already selected. A tap should give immediate feedback. Keep animation short and interruptible, respect reduced motion, and retain the draft on a failed write. Close the sheet on a successful local commit.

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
flutter build web
flutter build apk --debug
flutter build linux
```

Use `flutter run -d chrome`, `flutter run -d linux` and `flutter run -d <android-device-id>` for interaction checks. On each target, start a budget, top it up, record a Food purchase and a Savings contribution, then check both balances. Backdate an entry, delete and undo it, then reopen and check the ledger. In Chrome, additionally load the release web build from localhost, disconnect the network, reload, add an entry and reload again. Verify both the app shell and saved data are available.

Cover the worked example, last-day rounding, a negative Food/Miscellaneous balance, and a 30-day window crossing a month or year boundary. Check early restart, top-up, midnight/resume, future timestamp rejection on create and edit, and backdating into a prior period. Verify that changing the Savings target has no cash effect and that a Rent payment or Savings contribution preserves daily pacing. Check quick-add timing with a preselected category and a three-digit purchase. Check large text, reduced motion and keyboard entry on a narrow and a wide layout. Report which targets were exercised.
