//
//  File.swift
//  DomainLayer
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation

public struct Balance: Sendable {
    public let availableMinor: Double
    public let pendingMinor: Double
    public let currency: Currency
    public let lastUpdated: Date?
}
