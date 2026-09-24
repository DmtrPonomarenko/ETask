public struct TransactionsResponse: Codable, Sendable {
    public let items: [TransactionDto]
    public let nextCursor: String?
}
