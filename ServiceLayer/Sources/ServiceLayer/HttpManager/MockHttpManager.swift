import Foundation

final class MockHttpManager: HttpManagerProtocol {
    private let responses: [HttpConstants.Path: Data]

    init(responses: [HttpConstants.Path: Data]) {
        self.responses = responses
    }

    func request<T: Decodable>(router: any HttpRequestProtocol) async throws -> T {
        guard let data = responses[router.path] else {
            throw URLError(.notConnectedToInternet)
        }
        return try JSONDecoder.api().decode(T.self, from: data)
    }
}
