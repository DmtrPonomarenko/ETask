//
//  File.swift
//  ServiceLayer
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation

protocol HttpManagerProtocol {
    func request<T: Decodable>(router: HttpRequestProtocol) async throws -> T
}
