//
//  MoneyFormatter.swift
//  EthenaTask
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation
import DomainLayer

enum MoneyFormatter {
    /// Formats integer minor units. The formatter knows each currency's ISO 4217
    /// minor-unit exponent (USD 2, JPY 0), so ¥1280 isn't shown as ¥12.80.
    /// Returns nil for an unknown currency rather than guessing.
    static func string(minor: Double, currency: Currency) -> String? {
        guard currency != .unknown else { return nil }
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency.rawValue
        let value = Decimal(minor) / pow(10, formatter.maximumFractionDigits)
        return formatter.string(from: value as NSDecimalNumber)
    }
}
