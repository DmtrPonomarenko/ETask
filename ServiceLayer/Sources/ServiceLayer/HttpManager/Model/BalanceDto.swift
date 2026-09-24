import Foundation

public struct BalanceDto: Codable, Sendable {
    public let availableMinor: Int
    public let pendingMinor: Int
    public let currency: String
    public let asOf: Date?
}
