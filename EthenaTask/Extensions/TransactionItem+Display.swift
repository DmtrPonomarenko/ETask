//
//  TransactionItem+Display.swift
//  EthenaTask
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation
import DomainLayer
import SwiftUI

extension TransactionItem {

    var displayMinor: Double {
        state == .posted ? (postedAmountMinor ?? amountMinor) : amountMinor
    }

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
        AccountStoreContract.string(minor: minor, currency: currency) ?? "Amount unavailable"
    }

    var statusColor: Color {
        switch state {
        case .pending:
            .orange
        case .posted:
            .green
        case .reversed, .unknown:
            .secondary
        }
    }

    var amountColor: Color {
        if state == .reversed {
            return .secondary
        }
        return displayMinor > 0 ? .green : .primary
    }

    var amountFooter: String? {
        switch state {
        case .pending:
            "Some merchants, like hotels and fuel stations, authorise more than they finally charge. "
                + "The settled amount can differ and usually arrives within a few days."
        case .posted where authorisedMinorIfChanged != nil:
            "This settled for a different amount than was first authorised. "
                + "That's normal for some merchants. You're charged the settled amount."
        case .posted where postedAmountMinor == nil:
            "The merchant hasn't reported a settled amount yet, so we're showing the authorised amount."
        case .reversed:
            "This transaction was reversed and doesn't affect your balance."
        default:
            nil
        }
    }
}
