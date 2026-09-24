# What the build shows on the attached sample

These notes describe a successful load in the en_US locale. Times below are the fixture's UTC times. The app formats them in the device's time zone and groups rows by the device's local day.

## Launch
"Loading your account…" shows for 1–3 s. Then either:
- the Account screen appears, or
- about 1 launch in 3, the stub fails on purpose and "Can't load your account" appears with *Try again*.

## Balance header
| Line | Shows | Why |
|---|---|---|
| Available | **$1,284.50** | `available_minor: 128450`, USD |
| Pending | "-$240.00 pending" | `pending_minor: -24000`, the Hotel Aurelio authorisation |
| Updated | ⚠ orange "Updated 3 weeks ago · may be out of date" | `as_of` is 3 Sep 09:00Z. Anything older than an hour is flagged, and the wording depends on the day you run it |
| Note | ⓘ "Some recent transactions may not be included yet" | Ferry (3 Sep 14:00Z) happened after `as_of` |

## History (newest first, grouped by day)
| Section | Merchant · time (UTC) | Amount | Status line |
|---|---|---|---|
| Thursday, September 3 | Ferry · 14:00 | -$19.00 | Completed (green) |
| Wednesday, September 2 | Konbini · 11:20 | -¥1,280 | Completed (green) |
| | Sift Bakery · 09:05 | -$6.40 | Completed · settled amount not reported |
| Tuesday, September 1 | Hotel Aurelio · 18:40 | -$240.00 | Pending · final amount may differ (orange) |
| Sunday, August 30 | Zara refund · 11:00 | ~~$49.99~~ (grey) | Reversed · doesn't affect your balance |

Some rows land on a different day in far-away time zones:
- At UTC+5:20 and further east, Hotel Aurelio falls on Wed 2 Sep.
- At UTC+10 and further east, Ferry falls on Fri 4 Sep.
- West of UTC−9:05, Sift Bakery falls on Tue 1 Sep.

## Detail screen (tap a row)
| Merchant | Status | Authorised | Settled | Footer |
|---|---|---|---|---|
| Ferry | Completed | -$19.00 | -$19.00 | — |
| Konbini | Completed | -¥1,280 | -¥1,280 | — |
| Sift Bakery | Completed | -$6.40 | Not reported | The merchant hasn't reported a settled amount yet, so the authorised amount is shown |
| Hotel Aurelio | Pending | -$240.00 | Not settled yet | Hotels and fuel stations can authorise more than they finally charge |
| Zara refund | Reversed | $49.99 | Reversed | Reversed, doesn't affect your balance |

*Report a problem* opens "What's wrong with this transaction?" with four reasons, then shows a "Thanks, we've got your report" alert. This is a stub: nothing is sent (see DECISIONS).

## Sample-data quirks and how the build handles them
| Quirk | Handling |
|---|---|
| Items arrive unsorted | Sorted newest first and grouped by local day |
| Hotel Aurelio is `pending` but has `posted_amount_minor: -21500` (the spec says it's null while pending) | State wins: −$240.00 authorised, "Not settled yet". The −$215.00 is never shown |
| Sift Bakery is `posted` with `posted_amount_minor: null` | Shows the authorised −$6.40, labelled "settled amount not reported" |
| Konbini is in JPY on a USD account | Shown in yen with 0 decimals, with no conversion |
| `as_of` is older than the newest transaction | Balance flagged as possibly out of date, plus the "recent transactions" note |
| Zara refund is `reversed` but has a posted amount | Struck through in grey: "doesn't affect your balance" |
| `next_cursor: null` | Nothing more to load (pagination isn't implemented) |

## Not exercised by the sample
- **A posted item that settled for a different amount.** The row would show the settled amount with the authorised amount struck through beneath it, and the detail footer would explain the difference.
- **A positive posted amount.** It would show in green.
- **An unknown state or currency.** The row would show "Status unknown" or "Amount unavailable".

## Other states
| How | What you see |
|---|---|
| Debug menu ▸ Loading | Full-screen "Loading your account…" |
| Debug menu ▸ Failed, no data · or a launch the stub fails | "Can't load your account" with *Try again* |
| Debug menu ▸ No transactions | Balance header, then "No transactions yet" |
| Debug menu ▸ Refresh failed · or a pull to refresh the stub fails | The same data under an orange "Couldn't refresh · Showing data from ‹time›" banner with *Retry* |
| Debug menu ▸ Refreshing | The banner reads "Refreshing…" with a spinner |
