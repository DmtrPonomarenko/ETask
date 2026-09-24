# Decisions

## Clean Architecture
- **Decided to add Domaon and Service Layers

## Assumptions (where the brief is ambiguous)
- **`state` is the source of truth.** A `pending` item shows its authorised amount even when `posted_amount_minor` is set. The sample's Hotel Aurelio does this, although the spec says the field is null while pending. Showing −$215 as final before the charge settles is exactly the confident wrong number the brief warns about.
- **A `posted` item with a null settled amount** shows the authorised amount, labelled "settled amount not reported".
- **The balance comes from the server.** I never sum transactions into it. If `as_of` is more than an hour old, the balance is marked "may be out of date". Any transaction newer than `as_of` adds "some recent transactions may not be included yet".
- **No FX conversion.** Each transaction shows in its own currency. An unrecognised currency code or state shows "Amount unavailable" or "Status unknown", never a guess.

## Decided
- **A failed refresh keeps the last good data** under a banner that says when the data was fetched and offers Retry. The full-screen error appears only when there is nothing to show.
- **Loading is single-flight.** `.task`, pull-to-refresh, Retry and the debug menu all join one in-flight request instead of racing each other. A cancelled load is never reported as an error.
- **Money is `Int` minor units end to end** and is formatted through `Decimal`, so no floating point touches an amount. A fractional `amount_minor` fails decoding rather than being rounded.
- **The three layers are local SPM packages** (app → DomainLayer → ServiceLayer). DTOs stop at the mapper, so the UI only sees domain models. The cost is some glue code.
- **Every state is cheap to reach.** A DEBUG toolbar menu forces each screen state. The stub also waits 1–3 s and fails 1 request in 6, so the error and stale paths happen during normal use, not only when forced.

## Rejected
- **Computing the balance on the client.** During settlement it would disagree with the server, which is the support question we're trying to prevent.
- **Lossy decoding (skipping malformed items).** Dropping a row silently hides a money movement. A bad payload shows the error state instead.

## Left out
- **Pagination.** `next_cursor` is decoded but not followed; the sample returns null.
- **Persistence.** An offline cold start shows the error state rather than yesterday's balance. A disk cache would need the same staleness handling, and it didn't fit in three hours.
- **Sending the problem report.** *Report a problem* is a stub: nothing is sent. In production it would POST with an idempotency key and confirm only after the server acknowledges.
- **Wider tests.** Only `AccountRepository` is tested; the store's state machine, the display rules and the UI are not. Also left out: localisation and an iPad layout.

    ​​​​​✔ Test balanceKeepsMinorUnitsCurrencyAndAsOf() passed after 0.002 seconds.
    ✔ Test pendingPostedAmountIsPassedThroughForPresentationToIgnore() passed after 0.002 seconds.
    ✔ Test nullPostedAmountStaysNil() passed after 0.003 seconds.
    ✔ Test currencyIsKeptOnlyWhenItIsAnISOCode(raw:expected:) with 5 test cases passed after 0.003 seconds.
    ✔ Test statesMapAndUnknownStateIsNotGuessed() passed after 0.003 seconds.
    ✔ Test fractionalSecondTimestampsDecode() passed after 0.002 seconds.
    ✔ Test missingAsOfMeansUnknownUpdateTime() passed after 0.003 seconds.
    ✔ Test bundledFixturesDecode() passed after 0.003 seconds.
    ✔ Test failedRequestThrows() passed after 0.003 seconds.
    ✔ Test fractionalMinorAmountIsRejectedNotRounded() passed after 0.010 seconds.
    ✔ Suite AccountRepositoryTests passed after 0.011 seconds.
    ✔ Test run with 10 tests in 1 suite passed after 0.011 seconds.

## One thing the platform does for me
`NumberFormatter` with a `currencyCode` knows each ISO 4217 currency's minor-unit exponent. That's why ¥1,280 isn't shown as ¥12.80, and three-decimal currencies work without a table I'd have to maintain.

## One thing I chose not to use: `NWPathMonitor`
Having a network path doesn't mean a request will succeed: lifts, subway handovers and captive Wi-Fi all break that. A separate "online?" signal would sometimes contradict what's on screen. Only two things decide whether data is shown as current: the request's outcome and the server's `as_of`.

## Deployment target: iOS 17.0
iOS 17.0 is the lowest version with what this screen uses: Observation (`@Observable`), `ContentUnavailableView` and `containerRelativeFrame`. Going lower would mean back-porting them. A money app isn't optional software, so people who haven't updated still need to see their balance. Raising it to 18 would add no API I use. Every iOS 17 device can run 18, so the floor only matters for people who don't update, and I'd revisit it each September against the real user base. The packages also declare macOS 14, only so that `swift test` runs without a simulator.

## Line count
692 lines of Swift code: non-blank, non-comment, excluding tests and `Package.swift`. The raw count is 774. The command is in the README.

