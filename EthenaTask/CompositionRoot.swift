import DomainLayer

enum CompositionRoot {
    static func accountView() -> AccountView {
        AccountView(store: AccountStore(
            accountRepository: DomainLayerDataProvider.accountRepository
        ))
    }
}
