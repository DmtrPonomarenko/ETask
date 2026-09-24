import Foundation

public struct TransactionItem: Identifiable, Sendable {
    public let id: String
    public let merchant: String
    public let amountMinor: Int
    public let currencyCode: String?
    public let state: State
    public let occurredAt: Date
    public let postedAmountMinor: Int?
}

public extension TransactionItem {
    enum State: String, Sendable {
        case posted, pending, reversed, unknown
    }
}
