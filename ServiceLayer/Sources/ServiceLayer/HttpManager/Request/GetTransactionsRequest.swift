//
//  File.swift
//  ServiceLayer
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation

public struct GetTransactionsRequest: HttpRequestProtocol {
    public let path: HttpConstants.Path = .transactions
    public let method: HttpConstants.Method = .get

    public init() {}
}
