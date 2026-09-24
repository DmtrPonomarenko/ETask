import ServiceLayer

final class AccountRepository {
    typealias Mapper = AccountRepositoryMapper
    private let httpManager: HttpManagerProtocol

    init(httpManager: HttpManagerProtocol) {
        self.httpManager = httpManager
    }
}

extension AccountRepository: AccountRepositoryProtocol {
    func getBalance() async throws -> Balance {
        let response: BalanceDto = try await httpManager.request(router: GetBalanceRequest())
        return Mapper.mapRemoteToDomain(response)
    }
    
    func getTransactions() async throws -> [TransactionItem] {
        let response: TransactionsResponse = try await httpManager.request(router: GetTransactionsRequest())
        return Mapper.mapRemoteToDomain(response)
    }
}
