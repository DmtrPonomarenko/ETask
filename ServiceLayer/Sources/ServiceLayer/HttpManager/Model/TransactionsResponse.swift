//
//  TransactionsResponse.swift
//  ServiceLayer
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation

public struct TransactionsResponse: Codable, Sendable {
    public let items: [TransactionDto]
    public let nextCursor: String?
}
