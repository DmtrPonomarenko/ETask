public struct GetTransactionsRequest: HttpRequestProtocol {
    public let path: HttpConstants.Path = .transactions
    public let method: HttpConstants.Method = .get

    public init() {}
}
