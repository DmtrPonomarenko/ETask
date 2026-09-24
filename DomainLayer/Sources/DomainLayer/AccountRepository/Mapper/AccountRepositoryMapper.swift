import Foundation
import ServiceLayer

enum AccountRepositoryMapper {
    private static let isoCurrencyCodes = Set(Locale.Currency.isoCurrencies.map(\.identifier))

    // MARK: - Remote to Domain
    static func mapRemoteToDomain(_ from: BalanceDto) -> Balance {
        .init(
            availableMinor: from.availableMinor,
            pendingMinor: from.pendingMinor,
            currencyCode: currencyCode(from.currency),
            lastUpdated: from.asOf
        )
    }

    static func mapRemoteToDomain(_ from: TransactionsResponse) -> [TransactionItem] {
        from.items.map { mapRemoteToDomain($0) }
    }

    static func mapRemoteToDomain(_ from: TransactionDto) -> TransactionItem {
        .init(
            id: from.id,
            merchant: from.merchant,
            amountMinor: from.amountMinor,
            currencyCode: currencyCode(from.currency),
            state: .init(rawValue: from.state) ?? .unknown,
            occurredAt: from.occurredAt,
            postedAmountMinor: from.postedAmountMinor
        )
    }

    /// Only ISO 4217 codes survive; anything else becomes nil so the UI shows no number rather than a guessed one.
    private static func currencyCode(_ code: String) -> String? {
        isoCurrencyCodes.contains(code.uppercased()) ? code.uppercased() : nil
    }
}
