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
        case loaded(Model)
        case failed(String)
    }

    struct Model {
        let balance: Balance
        let transactions: [Transaction]
    }
}
