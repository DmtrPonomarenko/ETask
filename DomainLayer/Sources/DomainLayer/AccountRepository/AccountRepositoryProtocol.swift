//
//  File.swift
//  DomainLayer
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation

public protocol AccountRepositoryProtocol: Sendable {
    func getBalance() async throws -> Balance

    func getTransactions() async throws -> [TransactionItem]
}
