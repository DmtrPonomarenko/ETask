//
//  File.swift
//  ServiceLayer
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation

public struct GetBalanceRequest: HttpRequestProtocol {
    public let path: HttpConstants.Path = .balance
    public let method: HttpConstants.Method = .get

    public init() {}
}
