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
            content
                .refreshable {
                    await store.load()
                }
                .navigationTitle("Account")
                .navigationBarTitleDisplayMode(.large)
                #if DEBUG
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        debugMenu
                    }
                }
                #endif
        }
        .task {
            await store.load()
        }
    }

    #if DEBUG
    private var debugMenu: some View {
        Menu {
            ForEach(Contract.DebugState.allCases) { debugState in
                Button(debugState.rawValue) {
                    Task {
                        await store.apply(debugState)
                    }
                }
                .disabled(debugState.needsData && store.lastModel == nil)
            }
        } label: {
            Label("Screen state", systemImage: "slider.horizontal.3")
        }
    }
    #endif

    @ViewBuilder
    private var content: some View {
        switch store.state {
        case .loading:
            fullScreen {
                ProgressView("Loading your account…")
            }
        case let .failed(message):
            fullScreen {
                ContentUnavailableView {
                    Label("Can't load your account", systemImage: "wifi.exclamationmark")
                } description: {
                    Text(message)
                } actions: {
                    Button("Try again") {
                        Task {
                            await store.load()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        case let .loaded(model, refreshFailed):
            List {
                sections(model, refreshFailed: refreshFailed)
            }
        }
    }

    private func fullScreen(@ViewBuilder _ content: () -> some View) -> some View {
        ScrollView {
            content()
                .containerRelativeFrame([.horizontal, .vertical])
        }
        .background(Color(.systemGroupedBackground))
    }

    @ViewBuilder
    private func sections(_ model: Contract.Model, refreshFailed: Bool) -> some View {
        if refreshFailed {
            StaleBanner(fetchedAt: model.fetchedAt, isRefreshing: store.isRefreshing) { await store.load() }
        }
        Section {
            BalanceHeader(balance: model.balance, hasNewerTransactions: model.hasNewerTransactions)
        }
        if model.days.isEmpty {
            ContentUnavailableView("No transactions yet", systemImage: "list.bullet.rectangle")
                .containerRelativeFrame(.vertical) { height, _ in height * 0.6 }
                .listRowBackground(Color.clear)
        } else {
            ForEach(model.days) { section in
                Section {
                    ForEach(section.transactions) { transaction in
                        NavigationLink {
                            TransactionDetailView(transaction: transaction)
                        } label: {
                            TransactionRow(transaction: transaction)
                        }
                    }
                } header: {
                    Text(section.day, format: .dateTime.weekday(.wide).day().month(.wide))
                }
            }
        }
    }
}

#Preview {
    CompositionRoot.accountView()
}
