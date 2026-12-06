# Expense Tracker architecture

## Budget periods and entries

Each period has a user-chosen inclusive start and end date and an INR budget. A one-day period is valid. Periods can have gaps and must not overlap. When allowance arrives, the user can increase the current total or start another period. Periods carry no automatic balance forward. Adjusting a period's amount, dates or allocations recomputes its plan for the revised interval.

Allocations are nonnegative and their sum can be smaller than or equal to the total. Unallocated money is available for daily spending. Any spending category can receive an entry, even with a zero allocation. Keep signed balances and show the amount over a limit. The Savings allocation is a goal. Logging into Savings records a contribution.

Use the local calendar date and wall-clock time chosen by the user. Preserve that date when the device changes time zones. An entry belongs to whichever period contains its date. Entries in gaps remain visible in date lookup and automatically count if a period later covers them. A gap displays “No budget for this date” with an action to set one up. Entry creation still works.

## Balances in paise

| Display | Calculation and scope |
| --- | --- |
| Unallocated | Period budget less all allocations, including the Savings target. |
| Period remaining | Period budget less all recorded expenses and savings contributions dated in the period, including future entries. Display the date range beside this balance. |
| Spending category | Allocation less expenses for that category in the period. A category with spending and no allocation shows the amount over. |
| Savings | Contributions in the period against its target. An unfunded target still reserves its allocation from daily spending. |
| Daily spending total | All ordinary expenses on the selected date. List savings contributions separately from the spending total. A category filter adds a matching subtotal and leaves the full-day total visible. |

### Daily allowance

Use a rolling daily allowance. On day one, distribute the budget after reserving Savings across every day of the period. Each later morning, distribute what remains across the days still to go, including that day. Underspending and overspending therefore affect subsequent days. A future purchase immediately updates its category and period balance, and counts against the daily allowance on its entered date.

For any date in a period, use these steps in the domain calculation.

1. Sum ordinary expenses and savings contributions **before** that date, starting at the period boundary. The opening spendable pool is the period budget less earlier expenses and less the greater of the Savings target or earlier contributions. This reserves the goal and also accounts for contributions above it.
2. Divide that pool by the count of remaining calendar dates, inclusive. Use whole paise with division toward zero. Keep the remainder in the pool for later days. The final day gets the exact remaining pool.
3. Subtract the selected day's ordinary expenses from its opening allowance. Contributions within the reserved target use funds already set aside. For a contribution that crosses the goal, subtract only the newly uncovered excess from that day's allowance. Keep a negative result visible.

**Example.** For 10–13 June, a ₹5,000 budget with a ₹1,000 Savings target gives 10 June an opening allowance of ₹1,000. A ₹600 Food expense leaves ₹400 for that day. An additional ₹300 contribution to Savings leaves the day's ₹400 intact and the period balance at ₹4,100. On 11 June, ₹3,400 of spendable money is spread across three days, giving ₹1,133.33 for the day. A ₹200 purchase dated 13 June lowers the period balance to ₹3,900 and leaves the 11 June allowance at ₹1,133.33. Moving the ₹200 entry to 11 June changes that day's remaining allowance to ₹933.33.

Opening the dashboard selects today. Keep today's allowance tied to the device's current local day, even while browsing a different date or period. The period and category cards follow the selected date's period. The date section shows that day's total and, when browsing another budgeted day, its remaining allowance. Refresh today at local midnight and on app resume. Count calendar dates independently of elapsed clock hours.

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
- **Data** implements the interface. Persist and query the ledger with Drift, then map results to domain values. Enforce validity and non-overlap inside the same transaction that saves a period and its allocations. Use foreign keys and a unique period/category allocation pair.
- **Presentation** uses Flutter and Riverpod for the selected date, category filter, entry draft and live query subscriptions. Consume domain types. Start with dashboard and period editor routes in go_router. Open entry and date selection as overlays so returning preserves dashboard context.
- **App** supplies the database-backed repository to Riverpod. Data and presentation depend inward on domain. Keep Drift rows, SQL, Riverpod providers and widgets out of domain. Introduce additional features or abstractions when a second concrete workflow needs them.

## Persistent data model

| Table | Fields | Invariants |
| --- | --- | --- |
| Budget periods | ID, start date, end date, total paise | Ordered inclusive dates, unique ownership of each covered day, nonnegative total. |
| Categories | ID, display name, kind (expense or savings) | Seed Rent, Food, Miscellaneous and Savings once. Use a stable Savings ID. Custom categories have expense kind. |
| Allocations | Period ID, category ID, planned paise | One row per pair. A missing row means zero. |
| Entries | ID, category ID, amount paise, local date, local time, optional note and payment mode | Positive amount with at most two input decimal places. Category kind determines how it counts. |

Store dates as sortable ISO calendar dates and times as local time of day. Index entries by date and by category/date. Resolve period membership by date range so editing a timestamp can move an entry across periods in one write. Persist facts and derive totals through queries and domain arithmetic. On edit or delete, affected views update from the committed data. Undo restores the deleted entry with its original values and ID. Use a stable entry ID for save retries and guard repeated taps while saving.

Use native Drift/SQLite on Android and Linux. On Chrome, ship version-matched SQLite WASM and Drift worker assets with the app. Bundle and cache the Flutter shell, renderer, fonts and database assets needed to reopen offline. Check the actual database opening mode before reporting a successful durable save. Check in the application dependency lockfile and maintain schema migrations as tables evolve. [Drift platform support](https://drift.simonbinder.eu/platforms/) · [Drift web setup](https://drift.simonbinder.eu/platforms/web/)

## Entry and feedback flow

Add expense opens with the selected date and current local time. Use the active category filter first, then the most recently used category, then Food on first use. Show the chosen category and date before Save, especially when backdating. Selecting Savings changes the action label to “Add contribution”. Details allows unrestricted past or future date and time entry, note and payment mode.

Save once the amount is valid. Keep the sheet interactive while typing, disable duplicate submissions during the local write and retain input on failure. Watch the committed ledger for summary, category and daily updates. Use short value and progress transitions without rebuilding the keypad or resetting selection. Use amber at 80% of a spending allocation, an explicit limit-reached label at 100%, and muted coral beyond it. Savings uses emerald progress toward its goal. See [the project standards](../AGENTS.md) for interaction and verification criteria.
