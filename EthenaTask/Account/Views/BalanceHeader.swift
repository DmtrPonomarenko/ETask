//
//  BalanceHeader.swift
//  EthenaTask
//
//  Created by Dmitry Ponomarenko on 24.09.2026.
//

import SwiftUI
import DomainLayer

struct BalanceHeader: View {
    let balance: Balance
    let hasNewerTransactions: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Available")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(money(balance.availableMinor) ?? "Unavailable")
                .font(.largeTitle.bold())
                .monospacedDigit()
            if balance.pendingMinor != 0, let pending = money(balance.pendingMinor) {
                Text("\(pending) pending")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            updatedLabel
            if hasNewerTransactions {
                Label("Some recent transactions may not be included yet", systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var updatedLabel: some View {
        if let asOf = balance.lastUpdated {
            let isOld = Date.now.timeIntervalSince(asOf) > 60 * 60
            Label(
                "Updated \(asOf, format: .relative(presentation: .named))\(isOld ? " · may be out of date" : "")",
                systemImage: isOld ? "exclamationmark.triangle" : "clock"
            )
            .font(.footnote)
            .foregroundStyle(isOld ? Color.orange : Color.secondary)
        } else {
            Label("Update time unknown", systemImage: "exclamationmark.triangle")
                .font(.footnote)
                .foregroundStyle(.orange)
        }
    }

    private func money(_ minor: Double) -> String? {
        AccountStoreContract.string(minor: minor, currency: balance.currency)
    }
}
