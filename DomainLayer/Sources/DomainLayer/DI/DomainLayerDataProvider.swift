//
//  File.swift
//  DomainLayer
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation
import ServiceLayer

public enum DomainLayerDataProvider {
    public static let accountRepository: AccountRepositoryProtocol = AccountRepository(
        httpManager: ServiceLayerDataProvider.httpManager
    )
}
