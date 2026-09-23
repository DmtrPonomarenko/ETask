//
//  AccountView.swift
//  EthenaTask
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import SwiftUI
import DomainLayer

struct AccountView: View {
    typealias Contract = AccountStoreContract
    @State var store: AccountStore

    var body: some View {
        NavigationStack {
            // The List is always the root so the navigation bar never re-lays out between
            // states; loading/failed/empty are full-screen overlays on top of it.
            List {
                if case .loaded(let model, let refreshFailed) = store.state {
                    sections(model, refreshFailed: refreshFailed)
                }
            }
            .overlay { overlay }
            .refreshable { await store.load() }
            .navigationTitle("Account")
            .navigationBarTitleDisplayMode(.large)
            #if DEBUG
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { debugMenu }
            }
            #endif
        }
        .task { await store.load() }
    }

    #if DEBUG
    private var debugMenu: some View {
        Menu {
            ForEach(Contract.DebugState.allCases) { debugState in
                Button(debugState.rawValue) { Task { await store.apply(debugState) } }
                    .disabled(debugState.needsData && store.lastModel == nil)
            }
        } label: {
            Label("Screen state", systemImage: "slider.horizontal.3")
        }
    }
    #endif

    @ViewBuilder
    private var overlay: some View {
        switch store.state {
        case .loading:
            ProgressView("Loading your account…")
        case .failed(let message):
            ContentUnavailableView {
                Label("Can't load your account", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Try again") { Task { await store.load() } }
                    .buttonStyle(.borderedProminent)
            }
        case .loaded:
            EmptyView()
        }
    }

    @ViewBuilder
    private func sections(_ model: Contract.Model, refreshFailed: Bool) -> some View {
        let sorted = model.transactions.sorted { $0.occurredAt > $1.occurredAt }
        let hasNewerTransactions = model.balance.lastUpdated.map { asOf in
            sorted.contains { $0.occurredAt > asOf }
        } ?? false

        if refreshFailed {
            StaleBanner(fetchedAt: model.fetchedAt, isRefreshing: store.isRefreshing) { await store.load() }
        }
        Section {
            BalanceHeader(balance: model.balance, hasNewerTransactions: hasNewerTransactions)
        }
        if sorted.isEmpty {
            // Inside the List (not an overlay) so it scrolls with the balance card.
            ContentUnavailableView("No transactions yet", systemImage: "list.bullet.rectangle")
                .containerRelativeFrame(.vertical) { height, _ in height * 0.6 }
                .listRowBackground(Color.clear)
        }
        // One chronological list grouped by day; pending state is shown on the row itself.
        let days = Dictionary(grouping: sorted) { Calendar.current.startOfDay(for: $0.occurredAt) }
        ForEach(days.keys.sorted(by: >), id: \.self) { day in
            Section {
                ForEach(days[day] ?? []) { transaction in
                    NavigationLink {
                        TransactionDetailView(transaction: transaction)
                    } label: {
                        TransactionRow(transaction: transaction)
                    }
                }
            } header: {
                Text(day, format: .dateTime.weekday(.wide).day().month(.wide))
            }
        }
    }
}

private struct BalanceHeader: View {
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
        MoneyFormatter.string(minor: minor, currency: balance.currency)
    }
}

private struct StaleBanner: View {
    let fetchedAt: Date
    let isRefreshing: Bool
    let retry: () async -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark")
                .font(.title3)
                .foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 2) {
                Text(isRefreshing ? "Refreshing…" : "Couldn't refresh")
                    .font(.subheadline.weight(.semibold))
                Text("Showing data from \(fetchedAt, format: .dateTime.hour().minute())")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if isRefreshing {
                ProgressView()
            } else {
                Button("Retry") { Task { await retry() } }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
            }
        }
        .listRowBackground(Color.orange.opacity(0.12))
    }
}

private struct TransactionRow: View {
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
                    .foregroundStyle(statusColor)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(transaction.money(transaction.displayMinor))
                    .monospacedDigit()
                    .strikethrough(transaction.state == .reversed)
                    .foregroundStyle(amountColor)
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

    private var statusColor: Color {
        switch transaction.state {
        case .pending: .orange
        case .posted: .green
        case .reversed, .unknown: .secondary
        }
    }

    private var amountColor: Color {
        if transaction.state == .reversed { return .secondary }
        return transaction.displayMinor > 0 ? .green : .primary
    }
}

#Preview {
    CompositionRoot.accountView()
}
