import Foundation
import DomainLayer

enum AccountStoreContract {
    static let failureMessage = "We couldn't load your account. Check your connection and try again."

    static let reasons = [
        "I don't recognise this",
        "The amount is wrong",
        "I was charged twice",
        "Something else",
    ]

    enum State {
        case loading
        case loaded(Model, refreshFailed: Bool)
        case failed(String)
    }

    struct Model {
        let balance: Balance
        let days: [DaySection]
        let hasNewerTransactions: Bool
        let fetchedAt: Date
    }

    struct DaySection: Identifiable {
        let day: Date
        let transactions: [TransactionItem]

        var id: Date { day }
    }

    enum DebugState: String, CaseIterable, Identifiable {
        case live = "Live data"
        case loading = "Loading"
        case failed = "Failed, no data"
        case empty = "No transactions"
        case stale = "Refresh failed"
        case refreshing = "Refreshing"

        var id: Self { self }

        var needsData: Bool { [.empty, .stale, .refreshing].contains(self) }
    }

    static func string(minor: Int, currencyCode: String?) -> String? {
        guard let currencyCode else { return nil }
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currencyCode
        let value = Decimal(minor) / pow(10, formatter.maximumFractionDigits)
        return formatter.string(from: value as NSDecimalNumber)
    }
}
