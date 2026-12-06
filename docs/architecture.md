# Expense Tracker architecture

## Budget periods and entries

The local date a budget is added is its immutable `startDate`. Its inclusive end is `startDate + 29 calendar days`. A budget added on 10 June covers 10 June through 9 July. Use calendar arithmetic across month, year and daylight-saving boundaries.

- **Top up** adds a positive amount to the active period. Its dates and category allocations stay fixed. The increase is initially unallocated. Assigning some of it to Food or Miscellaneous increases their daily pool.
- **Start new budget** creates an independent 30-day period beginning today. If another window still covers today, the newly created budget becomes active. Keep the earlier budget, its dates, entries and balances available in history. Each entry belongs to at most one budget. There is no automatic transfer of unused funds.
- **Entry dates** use the user's local calendar date and wall-clock time. Default a new entry to the most recently started period covering that date, using creation order for a same-day restart. An edit that stays within its assigned period keeps that assignment. A move outside it resolves the period for the new date. A purchase dated in a gap can still be saved and found by date, with “No budget for this date” displayed. Daily lookup includes all entries on the selected date, including purchases logged before a same-day restart.
- **Future entries** are invalid for expenses and Savings alike. Limit the picker to today, and limit today's time selector to the current time. Independently check the proposed local timestamp against the current local clock when saving a create or edit. Accept equality, reject a later timestamp, and retain the draft for correction. Keep the recorded calendar date stable across time-zone changes.

## Balances in paise

Store and calculate all money in integer paise (₹1 = 100 paise). Parse decimal digits directly into paise. Allocations and targets are nonnegative and their sum may be less than or equal to the period budget. An expense may exceed either its allocation or the overall remaining balance.

| Display | Calculation and scope |
| --- | --- |
| Unallocated | Period budget including top-ups less all planned amounts, including the Savings target. This shows how much of the plan still needs assigning. |
| Overall remaining (spendable funds) | Period budget including top-ups less all ordinary expenses and all manual Savings contributions assigned to the period. Each entry debits this balance once. Setting or changing a target has zero cash effect. |
| Spending category | Its allocation less its expenses in the period. Show the signed result, including spending against a zero allocation. |
| Savings goal | Sum of manual Savings contributions against the target. Contributions can exceed the target. The full amount of every contribution reduces overall remaining. |
| Daily spending total | All ordinary expenses on the selected date, including Rent and custom categories. Show contributions separately. A category filter adds a matching subtotal and keeps the full-day total visible. |

### Food and Miscellaneous daily allowance

Use the **sum of the Food and Miscellaneous allocations** as the opening pool. Only purchases assigned to these two built-in categories consume it. Use stable category IDs for this rule. Rent, other standard or custom categories, the Savings target, contributions and unallocated funds are outside this calculation. A fixed expense or contribution can leave overall remaining below the Food/Miscellaneous pool. Display both values with explicit labels so the user can see the cash available and adjust the category plan if needed.

For a budgeted date `d`, use entries assigned to that period and calendar dates within its window. In the formulas, `÷` means integer division toward zero.

| Quantity | Formula in paise |
| --- | --- |
| Days left, including the selected day | `N = 1 + calendar days from d to the inclusive end` |
| Pool at the start of the day | `P = Food allocation + Miscellaneous allocation − Food/Miscellaneous spending before d` |
| Opening allowance | `A = P ÷ N` |
| Remaining for that day | `A − Food/Miscellaneous spending on d` |
| Pool after that day's purchases | `R = P − Food/Miscellaneous spending on d` |
| Next day's projected opening allowance | `R ÷ (N − 1)` when `N > 1`, assuming no further spending that day. On day 30 the opening allowance is the entire remaining pool. |

On each committed Food or Miscellaneous entry, reduce the entry day's remainder by the full amount and recalculate the following days from the reduced pool. Keep the entry day's opening allowance fixed for purchases on that day. This charges each purchase once. Fractional paise left by division remain available on later days. Keep deficits signed. Backdating, changing category, editing an amount, deleting and Undo all recompute from the ledger. Historical allowance views use that period's current allocations.

**Worked example.** A budget of ₹12,000 starts on 10 June. Allocate ₹4,500 to Food, ₹1,500 to Miscellaneous, ₹3,000 to Rent and ₹2,000 to the Savings target. This leaves ₹1,000 unallocated. The period opens with ₹12,000 spendable and a ₹6,000 everyday pool across 30 days.

| Action | Overall remaining | 10 June daily remaining | Projected 11 June opening |
| --- | ---: | ---: | ---: |
| Set the budget and targets | ₹12,000 | ₹200 | ₹206.89 if nothing is spent on 10 June |
| Log ₹80 Food on 10 June | ₹11,920 | ₹120 | ₹204.13 |
| Log ₹600 Rent on 10 June | ₹11,320 | ₹120 | ₹204.13 |
| Manually contribute ₹300 to Savings on 10 June | ₹11,020 | ₹120 | ₹204.13 |

On 11 June, the opening is 592,000 paise divided by 29, or 20,413 paise. A ₹50 Miscellaneous entry that day leaves ₹154.13 for 11 June. Correcting the ₹80 Food receipt from 10 June to 11 June restores 10 June's ₹200, changes 11 June's opening to ₹206.89, and leaves ₹76.89 after both purchases. Overall remaining stays at ₹10,970 through the date correction.

Opening the dashboard selects today. Keep today's Food/Miscellaneous allowance tied to the active period while browsing history. Period and category cards follow the selected budget. The date section shows the selected day's spending and its applicable allowance with the period identified. With no active period, show an action to start one. Refresh today at local midnight and on resume.

## Application structure

Use feature-first Clean Architecture. Budgets, categories and entries share one ledger and its accounting rules. A single feature keeps a change such as moving an expense between dates reviewable in one place. Layer-first would start with fewer directories at the cost of spreading each ledger workflow across the project.

```text
lib/
  main.dart                    App entry point
  app/                         Dependency wiring, go_router routes, theme
  features/ledger/
    domain/                    Entities, repository contract, rules and use cases
    data/                      Drift schema, database opening, queries and mapping
    presentation/              Dashboard, budget editor, entry sheet and Riverpod state
test/
  features/ledger/             Domain examples, repository and widget tests
```

- **Domain** uses Dart values and a ledger repository interface. Keep the daily calculation a deterministic function of a period, date and entry totals. Put coordinated changes such as validating and saving a period with its allocations in focused use cases. Simple reads can use repository methods directly.
- **Data** implements the interface. Persist and query the ledger with Drift, then map results to domain values. Save a period and its allocations atomically. Apply top-ups as atomic increments. Persist the resolved period assignment with each entry. Use foreign keys and a unique period/category allocation pair.
- **Presentation** uses Flutter and Riverpod for the selected date, category filter, entry draft and live query subscriptions. Consume domain types. Start with dashboard and period editor routes in go_router. Open entry and date selection as overlays so returning preserves dashboard context.
- **App** supplies the database-backed repository to Riverpod. Data and presentation depend inward on domain. Keep Drift rows, SQL, Riverpod providers and widgets out of domain. Introduce additional features or abstractions when a second concrete workflow needs them.

## Persistent data model

| Table | Fields | Invariants |
| --- | --- | --- |
| Budget periods | Creation-ordered ID, local start date, total paise including top-ups | Derive the inclusive end from the start. The active period is the newest one covering today. |
| Categories | ID, display name, kind (expense or savings) | Seed Rent, Food, Miscellaneous and Savings once. Use stable IDs for each built-in category. Custom categories have expense kind. |
| Allocations | Period ID, category ID, planned paise | One row per pair. A missing row means zero. |
| Entries | ID, nullable period ID, category ID, amount paise, local date, local time, optional note and payment mode | Positive amount with at most two input decimal places. Validate the timestamp on create and edit. |

Store dates as sortable ISO calendar dates and times as local time of day. Index entries by date and by period/category/date. Update the timestamp and any changed period assignment in one write. Persist facts and derive totals through queries and domain arithmetic. On edit or delete, affected views update from the committed data. Undo restores the deleted entry with its original values and ID. Use a stable entry ID for save retries and guard repeated taps while saving.

Use native Drift/SQLite on Android and Linux. On Chrome, ship version-matched SQLite WASM and Drift worker assets with the app. Bundle and cache the Flutter shell, renderer, fonts and database assets needed to reopen offline. Check the actual database opening mode before reporting a successful durable save. Check in the application dependency lockfile and maintain schema migrations as tables evolve. [Drift platform support](https://drift.simonbinder.eu/platforms/) · [Drift web setup](https://drift.simonbinder.eu/platforms/web/)

## Entry and feedback flow

Add expense opens with the selected date and current local time. Use the active category filter first, then the most recently used category, then Food on first use. Show the chosen category and date before Save, especially when backdating. Selecting Savings changes the action label to “Add contribution”. Details accepts a past or present timestamp, note and payment mode. Apply the same picker limits when editing an existing entry.

Save once the amount is valid. Keep the sheet interactive while typing, disable duplicate submissions during the local write and retain input on failure. Watch the committed ledger for summary, category and daily updates. Use short value and progress transitions without rebuilding the keypad or resetting selection. Use amber at 80% of a spending allocation, an explicit limit-reached label at 100%, and muted coral beyond it. Savings uses emerald progress toward its goal. See [the project standards](../AGENTS.md) for interaction and verification criteria.
