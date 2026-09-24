import ServiceLayer

public enum DomainLayerDataProvider {
    public static let accountRepository: AccountRepositoryProtocol = AccountRepository(
        httpManager: ServiceLayerDataProvider.httpManager
    )
}
