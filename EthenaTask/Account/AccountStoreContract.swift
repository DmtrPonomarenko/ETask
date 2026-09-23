//
//  AccountStoreContract.swift
//  EthenaTask
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation
import DomainLayer

enum AccountStoreContract {
    enum State {
        case loading
        case loaded(Model, refreshFailed: Bool)
        case failed(String)
    }

    struct Model {
        let balance: Balance
        let transactions: [TransactionItem]
        let fetchedAt: Date
    }

    static let failureMessage = "We couldn't load your account. Check your connection and try again."

    /// States a reviewer can force from the toolbar (DEBUG builds only).
    enum DebugState: String, CaseIterable, Identifiable {
        case live = "Live data"
        case loading = "Loading"
        case failed = "Failed, no data"
        case empty = "No transactions"
        case stale = "Refresh failed"
        case refreshing = "Refreshing"

        var id: Self { self }

        var needsData: Bool { [.empty, .stale, .refreshing].contains(self) }
    }
}
