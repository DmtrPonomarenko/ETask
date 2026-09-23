//
//  File.swift
//  ServiceLayer
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation

final class HttpManager: HttpManagerProtocol {
    func request<T>(router: any HttpRequestProtocol) async throws -> T where T : Decodable {
        let randomDelay = Double.random(in: 1...3)
        try await Task.sleep(for: .seconds(randomDelay))
    }
}
