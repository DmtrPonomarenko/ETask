public protocol HttpManagerProtocol: Sendable {
    func request<T: Decodable>(router: HttpRequestProtocol) async throws -> T
}
