//
//  TransactionItem+Display.swift
//  EthenaTask
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation
import DomainLayer

extension TransactionItem {
    /// The amount to treat as current. A pending item's `postedAmountMinor` is ignored:
    /// the API says it's null while pending, so it isn't authoritative.
    var displayMinor: Double {
        state == .posted ? (postedAmountMinor ?? amountMinor) : amountMinor
    }

    /// The authorised amount, only when it settled for something different.
    var authorisedMinorIfChanged: Double? {
        guard state == .posted, let posted = postedAmountMinor, posted != amountMinor else { return nil }
        return amountMinor
    }

    var stateTitle: String {
        switch state {
        case .pending: "Pending"
        case .posted: "Completed"
        case .reversed: "Reversed"
        case .unknown: "Status unknown"
        }
    }

    var statusNote: String {
        switch state {
        case .pending: "Pending · final amount may differ"
        case .posted: postedAmountMinor == nil ? "Completed · settled amount not reported" : "Completed"
        case .reversed: "Reversed · doesn't affect your balance"
        case .unknown: "Status unknown"
        }
    }

    func money(_ minor: Double) -> String {
        MoneyFormatter.string(minor: minor, currency: currency) ?? "Amount unavailable"
    }
}
