//
//  File.swift
//  ServiceLayer
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation

public struct BalanceDto: Codable, Sendable {
    public let availableMinor: Double
    public let pendingMinor: Double
    public let currency: String
    public let asOf: Date?
}
