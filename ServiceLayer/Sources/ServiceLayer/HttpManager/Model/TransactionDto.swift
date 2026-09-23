//
//  TransactionDto.swift
//  ServiceLayer
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation

public struct TransactionDto: Codable, Sendable {
    public let id: String
    public let merchant: String
    public let amountMinor: Double
    public let currency: String
    public let state: String
    public let occurredAt: Date
    public let postedAmountMinor: Double?
}
