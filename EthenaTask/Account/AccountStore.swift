//
//  AccountStore.swift
//  EthenaTask
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation
import DomainLayer

@Observable
final class AccountStore {
    typealias Contract = AccountStoreContract
    private let accountRepository: AccountRepositoryProtocol

    private(set) var state: Contract.State = .loading
    private(set) var isRefreshing = false
    private(set) var lastModel: Contract.Model?
    private var loadTask: Task<Void, Never>?

    init(accountRepository: AccountRepositoryProtocol) {
        self.accountRepository = accountRepository
    }

    /// Single-flight: callers (initial .task, pull-to-refresh, Retry) join the load already
    /// in flight instead of racing it. If a waiting caller is cancelled (the view went away),
    /// the load is cancelled too.
    func load() async {
        // Never join a load that's already been cancelled; start a fresh one instead.
        if loadTask?.isCancelled == true {
            loadTask = nil
        }
        let task = loadTask ?? startLoad()
        await withTaskCancellationHandler {
            await task.value
        } onCancel: {
            task.cancel()
        }
        if loadTask == task {
            loadTask = nil
        }
    }
}

// MARK: - Private
private extension AccountStore {
    func startLoad() -> Task<Void, Never> {
        let task = Task { await performLoad() }
        loadTask = task
        return task
    }

    func performLoad() async {
        if case .failed = state {
            state = .loading
        }
        isRefreshing = true
        defer {
            isRefreshing = false
        }
        do {
            async let balance = accountRepository.getBalance()
            async let transactions = accountRepository.getTransactions()
            let model = try await Contract.Model(
                balance: balance,
                transactions: transactions,
                fetchedAt: .now
            )
            lastModel = model
            state = .loaded(model, refreshFailed: false)
        } catch where Task.isCancelled {
            // Cancelled, not failed: don't show an error. Only reachable when the view went
            // away, and its .task starts a fresh load if it comes back.
            return
        } catch {
            if case .loaded(let model, _) = state {
                state = .loaded(model, refreshFailed: true)
            } else {
                state = .failed(Contract.failureMessage)
            }
        }
    }
}

#if DEBUG
extension AccountStore {
    func apply(_ debugState: Contract.DebugState) async {
        isRefreshing = false
        switch debugState {
        case .live:
            await load()
        case .loading:
            state = .loading
        case .failed:
            state = .failed(Contract.failureMessage)
        case .empty:
            guard let lastModel else {
                return
            }
            let empty = Contract.Model(
                balance: lastModel.balance,
                transactions: [],
                fetchedAt: lastModel.fetchedAt
            )
            state = .loaded(empty, refreshFailed: false)
        case .stale, .refreshing:
            guard let lastModel else {
                return
            }
            state = .loaded(lastModel, refreshFailed: true)
            isRefreshing = debugState == .refreshing
        }
    }
}
#endif
