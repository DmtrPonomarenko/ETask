//
//  TransactionDetailView.swift
//  EthenaTask
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import SwiftUI
import DomainLayer

struct TransactionDetailView: View {
    let transaction: TransactionItem

    @State private var isReportDialogShown = false
    @State private var isReportSentShown = false
    @State private var reportedReason = ""

    private let reasons = [
        "I don't recognise this",
        "The amount is wrong",
        "I was charged twice",
        "Something else",
    ]

    var body: some View {
        Form {
            Section {
                LabeledContent("Merchant", value: transaction.merchant)
                LabeledContent("Status", value: transaction.stateTitle)
                LabeledContent("Date") {
                    Text(transaction.occurredAt, format: .dateTime.day().month().year().hour().minute())
                }
            }
            Section {
                LabeledContent("Authorised", value: transaction.money(transaction.amountMinor))
                LabeledContent("Settled", value: settledText)
            } header: {
                Text("Amount")
            } footer: {
                if let amountFooter { Text(amountFooter) }
            }
            Section {
                Button("Report a problem", role: .destructive) { isReportDialogShown = true }
            }
        }
        .navigationTitle(transaction.merchant)
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "What's wrong with this transaction?",
            isPresented: $isReportDialogShown,
            titleVisibility: .visible
        ) {
            ForEach(reasons, id: \.self) { reason in
                Button(reason) {
                    // No report endpoint in the brief, so this is a local stub.
                    reportedReason = reason
                    isReportSentShown = true
                }
            }
        }
        .alert("Thanks, we've got your report", isPresented: $isReportSentShown) {
            Button("OK") {}
        } message: {
            Text("\"\(reportedReason)\". We'll review this transaction and get back to you.")
        }
    }

    private var settledText: String {
        switch transaction.state {
        case .pending: "Not settled yet"
        case .reversed: "Reversed"
        case .posted, .unknown: transaction.postedAmountMinor.map(transaction.money) ?? "Not reported"
        }
    }

    private var amountFooter: String? {
        switch transaction.state {
        case .pending:
            "Some merchants, like hotels and fuel stations, authorise more than they finally charge. "
                + "The settled amount can differ and usually arrives within a few days."
        case .posted where transaction.authorisedMinorIfChanged != nil:
            "This settled for a different amount than was first authorised. "
                + "That's normal for some merchants. You're charged the settled amount."
        case .posted where transaction.postedAmountMinor == nil:
            "The merchant hasn't reported a settled amount yet, so we're showing the authorised amount."
        case .reversed:
            "This transaction was reversed and doesn't affect your balance."
        default:
            nil
        }
    }
}
