import Foundation

public struct Balance: Sendable {
    public let availableMinor: Int
    public let pendingMinor: Int
    public let currencyCode: String?
    public let lastUpdated: Date?
}
