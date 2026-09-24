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

    func load() async {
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
            let model = try await makeModel(
                balance: balance,
                transactions: transactions,
                fetchedAt: .now
            )
            lastModel = model
            state = .loaded(model, refreshFailed: false)
        } catch where Task.isCancelled {
            return
        } catch {
            if case .loaded(let model, _) = state {
                state = .loaded(model, refreshFailed: true)
            } else {
                state = .failed(Contract.failureMessage)
            }
        }
    }

    func makeModel(
        balance: Balance,
        transactions: [TransactionItem],
        fetchedAt: Date
    ) -> Contract.Model {
        let sorted = transactions.sorted { $0.occurredAt > $1.occurredAt }
        let hasNewerTransactions = balance.lastUpdated.map { asOf in
            sorted.contains { $0.occurredAt > asOf }
        } ?? false
        let byDay = Dictionary(grouping: sorted) { Calendar.current.startOfDay(for: $0.occurredAt) }
        let days = byDay.keys.sorted(by: >).map { day in
            Contract.DaySection(day: day, transactions: byDay[day] ?? [])
        }
        return Contract.Model(
            balance: balance,
            days: days,
            hasNewerTransactions: hasNewerTransactions,
            fetchedAt: fetchedAt
        )
    }
}

// MARK: - Debug state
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
            let empty = makeModel(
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
