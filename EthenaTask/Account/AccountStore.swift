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

    init(accountRepository: AccountRepositoryProtocol) {
        self.accountRepository = accountRepository
    }

    func load() async {
        do {
            async let balance = accountRepository.getBalance()
            async let transactions = accountRepository.getTransactions()
            let result = try await (balance, transactions)
            debugPrint(result.0, result.1)
        } catch {
            debugPrint(error)
        }
    }
}
