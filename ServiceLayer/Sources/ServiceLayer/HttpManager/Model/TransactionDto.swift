import Foundation

public struct TransactionDto: Codable, Sendable {
    public let id: String
    public let merchant: String
    public let amountMinor: Int
    public let currency: String
    public let state: String
    public let occurredAt: Date
    public let postedAmountMinor: Int?
}
