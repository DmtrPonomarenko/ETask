public protocol AccountRepositoryProtocol: Sendable {
    func getBalance() async throws -> Balance

    func getTransactions() async throws -> [TransactionItem]
}
