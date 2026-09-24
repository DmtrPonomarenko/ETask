public struct GetBalanceRequest: HttpRequestProtocol {
    public let path: HttpConstants.Path = .balance
    public let method: HttpConstants.Method = .get

    public init() {}
}
