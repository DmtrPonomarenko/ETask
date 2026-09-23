//
//  File.swift
//  ServiceLayer
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation

final class HttpManager: HttpManagerProtocol {
    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    func request<T>(router: any HttpRequestProtocol) async throws -> T where T : Decodable {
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
