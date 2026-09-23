//
//  File.swift
//  DomainLayer
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation
import ServiceLayer

enum AccountRepositoryMapper {
    // MARK: - Remote to Domain
    static func mapRemoteToDomain(_ from: BalanceDto) -> Balance {
        .init(
            availableMinor: from.availableMinor,
            pendingMinor: from.pendingMinor,
            currency: .init(rawValue: from.currency) ?? .unknown,
            lastUpdated: from.asOf
        )
    }

    static func mapRemoteToDomain(_ from: TransactionsResponse) -> [TransactionItem] {
        from.items.map { mapRemoteToDomain($0) }
    }

    static func mapRemoteToDomain(_ from: TransactionDto) -> TransactionItem {
        .init(
            id: from.id,
            merchant: from.merchant,
            amountMinor: from.amountMinor,
            currency: .init(rawValue: from.currency) ?? .unknown,
            state: .init(rawValue: from.state) ?? .unknown,
            occurredAt: from.occurredAt,
            postedAmountMinor: from.postedAmountMinor
        )
    }
}
