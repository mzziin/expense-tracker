# Expense Tracker architecture

## Allowance period

Start a budget on the local date the allowance arrives. The window runs from `startDate` through `startDate + (durationDays - 1) calendar days`, inclusive. Duration is a positive whole number and defaults to 30 days for new and existing budgets. For example, a 30-day budget started on 10 June runs through 9 July. Count civil dates across month and year boundaries.

Setup asks for the allowance amount and optional named fixed costs such as Rent. Show the resulting spendable pool and day-one allowance before Save. Commit the period and its fixed deductions together. A ₹2,000 Rent allocation consumes ₹2,000 at setup. It appears in the period’s fixed-cost breakdown, and paying the bill from that money requires no further entry.

A top-up is a dated addition to the active pool and preserves the end date. Starting a new budget creates an independent window with its own allowance and fixed costs. On an early restart, the newest period covering today is active. Keep earlier balances and entry assignments in history. The new period starts with the newly entered allowance. Confirming budget deletion permanently removes the period and its assigned purchases, top-ups and fixed costs in one transaction. Deletion uses the budget ID so overlapping periods and unassigned entries remain available.

## Rolling daily budget

Use one spendable pool. Food, Miscellaneous and custom purchase tags identify what the user bought. Each purchase consumes the same pool. Savings is a transfer the user records when it happens. There is no Savings deduction at setup.

For a date `d` in the period, sum only records assigned to that period. Every monetary operand is an integer number of paise (₹1 = 100 paise). Parse decimal input directly into paise and divide toward zero. Preserve signed balances when spending exceeds a limit.

| Quantity | Calculation |
| --- | --- |
| Initial pool | Allowance received minus all setup fixed deductions. |
| Days left, including `d` | One plus the calendar-day difference between `d` and the inclusive end date. |
| Pool used to set the allowance for `d` | Initial pool + wallet returns through `d` + top-ups **through** `d` − Savings transfers **through** `d` − everyday purchases **before** `d`. |
| Allowance for `d` | Divide that pool by days left, using whole paise. |
| Today’s Remaining Budget (when `d` is today) | Allowance for `d` minus all everyday purchases **on** `d`. |
| Spendable balance at the end of `d`, or live so far today | Pool used to set the allowance for `d` minus purchases on `d`. |
| Projected allowance for the next day | Divide the spendable balance by the number of days **after** `d`, assuming no further activity. Omit the projection on the final day. |
| Saved this period | Contributions less returns to this budget. Global Savings also includes direct withdrawals and deletion adjustments. |

A purchase reduces today’s remaining budget rupee for rupee. A Savings transfer reduces spendable funds by its full amount and spreads that reduction over the transfer day and the days still ahead. A top-up increases the same pool on its recorded date. A backdated correction changes the affected day and later balances. Recompute from the dated records after edits, deletion or Undo. Division remainders stay in the spendable pool. On the final day the divisor is one.

### Acceptance example

The user receives ₹8,000 on 10 June and sets aside ₹2,000 for Rent at setup. All amounts below are the balances **after** the listed action.

| Date and action | Spendable balance | Today’s Remaining Budget | Saved this period |
| --- | ---: | ---: | ---: |
| 10 June · Start the budget | ₹6,000 | ₹200 | ₹0 |
| 10 June · Food, ₹120, “Porotta & chicken curry” | ₹5,880 | ₹80 | ₹0 |
| 10 June · Miscellaneous, ₹80, “Bus ticket” | ₹5,800 | ₹0 | ₹0 |
| 11 June · Open the dashboard, 29 days left | ₹5,800 | ₹200 | ₹0 |
| 11 June · Transfer ₹290 to Savings | ₹5,510 | ₹190 | ₹290 |
| 11 June · Spend ₹50 under a custom tag | ₹5,460 | ₹140 | ₹290 |

With no further entries on 11 June, the projected 12 June allowance is ₹5,460 divided by 28, or ₹195. The 11 June purchase total is ₹50. The ₹290 transfer appears separately. Deleting that transfer restores ₹290 to the pool and brings 11 June’s remaining budget to ₹150.

## Screens and entry flow

- **Dashboard.** Lead with Today’s Remaining Budget and the edit action, followed by the spendable balance, days left and end date. Show budget names in the budget selector and edit dialog. Category cards show recorded totals and filter the list. The horizontal budget actions place Fixed costs after Savings and leave its leading edge visible on phone-width active budgets as a swipe cue. Fixed costs opens the selected budget’s setup deductions in a sheet. The daily list and its total show entries for the chosen date and budget. When browsing a date outside the chosen budget, the list uses the period covering that date or shows unassigned entries if there is no period. The headline shows the selected period as of today, or as of its final day if that period has ended. Label a final-day allowance with its date. The date picker changes the daily lookup while the budget selector controls the headline.
- **Quick entry.** Open an amount-first sheet with a native decimal amount field, Food, Miscellaneous and custom category chips, an optional note and a visible Save action. Default to the selected expense tag, then the last-used expense tag, then Food. Selecting Savings changes the action to “Transfer to Savings”. Keep the date visible when backdating. Preserve the draft on a failed write.
- **Lookup and correction.** Use a horizontal date strip and compact date picker. A date’s spending total sums everyday purchases, including custom tags. Display transfers and setup deductions separately. Filtering shows a category subtotal alongside the day total. Edit or delete a logged entry and offer Undo after deletion.
- **Dates.** Default to the selected day and current local time. Disable future dates and future times today. Recheck the local timestamp against the current clock on create and edit. Store the entered civil date so travel preserves the original spending day. Refresh today at midnight and on resume.

## Application structure

Organize the ledger as one feature with domain, data and presentation layers. Keeping a purchase, its budget effect and its presentation in one feature makes a change to the entry flow easy to trace.

```text
lib/
  main.dart                      App entry point
  app/                           Dependency wiring, go_router routes, theme
  features/ledger/
    domain/                      Period, entries, repository interface, budget arithmetic
    data/                        Drift tables, queries, mapping, platform database opening
    presentation/                Dashboard, setup, quick entry and Riverpod state
test/
  features/ledger/               Domain, repository and interaction checks
```

Domain is pure Dart. Use a function for allowance calculations, pass the date and clock explicitly to date-sensitive rules, and use a focused operation to start a period with its fixed costs. Data implements the domain repository. Presentation consumes domain values through Riverpod. App wires the repository and router. Start with dashboard and setup routes, keeping entry and date selection as overlays. Simple reads can use the repository directly.

## Local data model

| Table | Stored facts | Rules |
| --- | --- | --- |
| Budget periods | Creation-ordered ID, display name, local start date, duration in days, original allowance in paise | Require a nonblank name on creation and rename. Existing unnamed periods display their start date. Names can repeat. The ID owns ledger history and stays fixed through a rename. Derive the end date from the start date and duration. Editing a duration recalculates the period from its original start. An edit must keep all assigned entries within the period. |
| Fixed deductions | ID, period ID, bill label, amount in paise | Optional setup rows. Each amount is positive and their sum can use up to the full opening allowance. |
| Expense tags | ID, label | Seed Food and Miscellaneous. Custom tags share their purchase behavior. |
| Ledger entries | ID, period ID, local date, local time, kind, amount in paise, optional expense tag and note | Kinds are purchase, Savings transfer and top-up. A purchase requires a tag. A transfer or top-up is identified by its kind. Amounts are positive. |

Use a nullable period reference for purchases or transfers entered on a past date outside any budget. They appear in lookup. A top-up requires an active period. A new purchase or Savings transfer belongs to the explicitly selected budget and must use a date in that period. With no explicit selection, use the newest period covering the entry date. Preserve its assignment on edit while the date remains in that period. If the date moves outside, require an explicit destination before writing. Same-day restarts preserve the ownership of earlier entries.

Use a transaction and stable operation ID for setup so retrying Save cannot duplicate the period or its fixed costs. Use stable entry IDs for quick-add retries and restore the same entry on Undo. Index by local date and by period/date. Derive balances from committed facts, then update the affected Riverpod views without resetting the date, scroll position or amount draft.

An expense save checks its prior or selected period directly and only searches for a covering period when the date needs an assignment. The live dashboard consumes a consistent ledger snapshot. It indexes entries once per snapshot by period and civil day, reuses those lookups when the date or filter changes, and builds category rows and entry tiles as they approach the viewport.

Use Drift with native SQLite on Android and Linux. For Chrome, ship the matching SQLite WASM and Drift worker assets. Cache the app shell, renderer, fonts and database assets needed to reopen offline after the first successful load. Verify persistence across a browser reload. See [Drift platform support](https://drift.simonbinder.eu/platforms/), [Drift web setup](https://drift.simonbinder.eu/platforms/web/) and [project verification commands](../AGENTS.md).

## Wallet and period lifecycle

Schema v4 keeps existing Savings record IDs, timestamps and amounts in place. The same movement supplies both wallet and period calculations. Deleting a period detaches its wallet movements with the former budget ID and name. The confirmation shows gross contributions, returns to that period, net contribution floored at zero, current wallet, and both outcomes. Record an explicit current-time adjustment for removal or reset. Validate the wallet timeline in timestamp and ID order within the write transaction.

A return occurs now and requires a destination covering today. A direct withdrawal only reduces Savings. Expenses use the date and owner displayed in history, including an explicit unassigned destination. Only active periods appear in the main selector. Management includes scheduled and ended periods. Scheduled fixed costs reserve money in their own period. Expense tags can be archived while retaining their historical labels.

At midnight or resume, offer positive closed-day surplus oldest first within a budget. Keeping it records the decision without a credit. Saving posts a wallet contribution on acceptance, capped by remaining funds. Keep the accepted source day in its unique record ID and record the budget/day decision atomically. Keep all advances the review date for that budget. Post-expiry contributions from final-day surplus settle the remaining closing funds. Existing budgets start review at migration.
