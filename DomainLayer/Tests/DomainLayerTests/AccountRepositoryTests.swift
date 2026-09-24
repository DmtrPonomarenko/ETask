import Foundation
import ServiceLayer
import Testing
@testable import DomainLayer

private let usdBalance = #"""
{ "available_minor": 128450, "pending_minor": -24000, "currency": "USD", "as_of": "2026-09-03T09:00:00Z" }
"""#

private func makeRepository(balance: String = usdBalance, transactions: String = page()) -> AccountRepository {
    AccountRepository(httpManager: ServiceLayerDataProvider.mockHttpManager(responses: [
        .balance: Data(balance.utf8),
        .transactions: Data(transactions.utf8),
    ]))
}

/// The JSON the app bundles, read from disk because ServiceLayer's `Bundle.module` isn't visible here.
private func bundledJSON(_ name: String) throws -> Data {
    let root = URL(filePath: #filePath)
        .deletingLastPathComponent()  // DomainLayerTests
        .deletingLastPathComponent()  // Tests
        .deletingLastPathComponent()  // DomainLayer
        .deletingLastPathComponent()  // repo root
    return try Data(contentsOf: root.appending(path: "ServiceLayer/Sources/ServiceLayer/Resources/\(name).json"))
}

private func page(_ items: String...) -> String {
    #"{ "items": [\#(items.joined(separator: ","))], "next_cursor": null }"#
}

private func item(
    id: String = "t1",
    amount: String = "-1900",
    currency: String = "USD",
    state: String = "posted",
    occurredAt: String = "2026-09-03T14:00:00Z",
    posted: String = "null"
) -> String {
    #"""
    { "id": "\#(id)", "merchant": "Ferry", "amount_minor": \#(amount), "currency": "\#(currency)",
      "state": "\#(state)", "occurred_at": "\#(occurredAt)", "posted_amount_minor": \#(posted) }
    """#
}

@Suite struct AccountRepositoryTests {
    @Test func balanceKeepsMinorUnitsCurrencyAndAsOf() async throws {
        let balance = try await makeRepository().getBalance()
        let asOf = try Date("2026-09-03T09:00:00Z", strategy: .iso8601)

        #expect(balance.availableMinor == 128_450)
        #expect(balance.pendingMinor == -24_000)
        #expect(balance.currencyCode == "USD")
        #expect(balance.lastUpdated == asOf)
    }

    @Test func missingAsOfMeansUnknownUpdateTime() async throws {
        let json = #"{ "available_minor": 0, "pending_minor": 0, "currency": "EUR", "as_of": null }"#
        let balance = try await makeRepository(balance: json).getBalance()

        #expect(balance.lastUpdated == nil)
    }

    @Test(arguments: [("EUR", "EUR"), ("eur", "EUR"), ("GBP", "GBP"), ("XYZ", nil), ("", nil)] as [(String, String?)])
    func currencyIsKeptOnlyWhenItIsAnISOCode(raw: String, expected: String?) async throws {
        let items = try await makeRepository(transactions: page(item(currency: raw))).getTransactions()

        #expect(items.first?.currencyCode == expected)
    }

    @Test func statesMapAndUnknownStateIsNotGuessed() async throws {
        let items = try await makeRepository(transactions: page(
            item(id: "a", state: "posted", posted: "-1900"),
            item(id: "b", state: "pending"),
            item(id: "c", state: "reversed"),
            item(id: "d", state: "disputed")
        )).getTransactions()

        #expect(items.map(\.state) == [.posted, .pending, .reversed, .unknown])
    }

    @Test func nullPostedAmountStaysNil() async throws {
        let items = try await makeRepository(transactions: page(item(posted: "null"))).getTransactions()

        #expect(items.first?.amountMinor == -1900)
        #expect(items.first?.postedAmountMinor == nil)
    }

    @Test func pendingPostedAmountIsPassedThroughForPresentationToIgnore() async throws {
        let items = try await makeRepository(transactions: page(item(state: "pending", posted: "-21500"))).getTransactions()

        #expect(items.first?.state == .pending)
        #expect(items.first?.postedAmountMinor == -21_500)
    }

    @Test func fractionalSecondTimestampsDecode() async throws {
        let items = try await makeRepository(
            transactions: page(item(occurredAt: "2026-09-03T14:00:00.250Z"))
        ).getTransactions()
        let expected = try Date("2026-09-03T14:00:00Z", strategy: .iso8601).addingTimeInterval(0.25)
        let transaction = try #require(items.first)

        #expect(abs(transaction.occurredAt.timeIntervalSince(expected)) < 0.001)
    }

    @Test func fractionalMinorAmountIsRejectedNotRounded() async {
        await #expect(throws: (any Error).self) {
            try await makeRepository(transactions: page(item(amount: "-19.5"))).getTransactions()
        }
    }

    @Test func failedRequestThrows() async {
        let repository = AccountRepository(httpManager: ServiceLayerDataProvider.mockHttpManager(responses: [:]))

        await #expect(throws: (any Error).self) {
            try await repository.getBalance()
        }
    }

    @Test func bundledFixturesDecode() async throws {
        let repository = AccountRepository(httpManager: ServiceLayerDataProvider.mockHttpManager(responses: [
            .balance: try bundledJSON("balance"),
            .transactions: try bundledJSON("transactions"),
        ]))

        let balance = try await repository.getBalance()
        let items = try await repository.getTransactions()

        #expect(balance.currencyCode != nil)
        #expect(!items.isEmpty)
    }
}
