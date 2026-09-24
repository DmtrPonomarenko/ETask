//
//  TransactionRow.swift
//  EthenaTask
//
//  Created by Dmitry Ponomarenko on 24.09.2026.
//

import SwiftUI
import DomainLayer

struct TransactionRow: View {
    let transaction: TransactionItem

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.merchant)
                Text(transaction.occurredAt, format: .dateTime.hour().minute())
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(transaction.statusNote)
                    .font(.caption)
                    .foregroundStyle(transaction.statusColor)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(transaction.money(transaction.displayMinor))
                    .monospacedDigit()
                    .strikethrough(transaction.state == .reversed)
                    .foregroundStyle(transaction.amountColor)
                if let authorised = transaction.authorisedMinorIfChanged {
                    Text(transaction.money(authorised))
                        .font(.caption)
                        .strikethrough()
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("originally \(transaction.money(authorised))")
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}
