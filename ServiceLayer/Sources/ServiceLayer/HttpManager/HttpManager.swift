import Foundation

public final class HttpManager: HttpManagerProtocol {
    private let responses: [HttpConstants.Path: Data]?
    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .custom { decoder in
            let string = try decoder.singleValueContainer().decode(String.self)
            if let date = try? Date(string, strategy: .iso8601) {
                return date
            }
            return try Date(string, strategy: Date.ISO8601FormatStyle(includingFractionalSeconds: true))
        }
        return decoder
    }()

    /// Tests pass canned `responses`, answered immediately; the app uses the bundled JSON.
    public init(responses: [HttpConstants.Path: Data]? = nil) {
        self.responses = responses
    }

    public func request<T>(router: any HttpRequestProtocol) async throws -> T where T : Decodable {
        if let responses {
            guard let data = responses[router.path] else {
                throw HttpError.somethingWentWrong
            }
            return try decoder.decode(T.self, from: data)
        }

        guard Int.random(in: 0...5) != 0 else {
            throw HttpError.somethingWentWrong
        }
        let randomDelay = Double.random(in: 1...3)
        try await Task.sleep(for: .seconds(randomDelay))

        var url: URL?
        switch router.path {
        case .balance:
            url = Bundle.module.url(forResource: "balance", withExtension: "json")
        case .transactions:
            url = Bundle.module.url(forResource: "transactions", withExtension: "json")
        }

        guard let url else {
            throw HttpError.somethingWentWrong
        }

        let data = try Data(contentsOf: url)
        return try decoder.decode(T.self, from: data)
    }
}
