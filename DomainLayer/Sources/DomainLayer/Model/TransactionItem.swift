//
//  File.swift
//  DomainLayer
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation

public struct TransactionItem: Identifiable, Sendable {
    public let id: String
    public let merchant: String
    public let amountMinor: Double
    public let currency: Currency
    public let state: State
    public let occurredAt: Date
    public let postedAmountMinor: Double?
}

public extension TransactionItem {
    enum State: String, Sendable {
        case posted, pending, reversed, unknown
    }
}
