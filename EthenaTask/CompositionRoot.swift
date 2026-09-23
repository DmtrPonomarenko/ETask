//
//  CompositionRoot.swift
//  EthenaTask
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation
import DomainLayer

enum CompositionRoot {
    static func accountView() -> AccountView {
        AccountView(store: AccountStore(
            accountRepository: DomainLayerDataProvider.accountRepository
        ))
    }
}
