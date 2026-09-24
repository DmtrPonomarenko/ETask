//
//  TransactionDetailView.swift
//  EthenaTask
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import SwiftUI
import DomainLayer

struct TransactionDetailView: View {
    typealias Contract = AccountStoreContract
    let transaction: TransactionItem

    @State private var isReportDialogShown = false
    @State private var isReportSentShown = false
    @State private var reportedReason = ""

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
                if let amountFooter = transaction.amountFooter {
                    Text(amountFooter)
                }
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
            ForEach(Contract.reasons, id: \.self) { reason in
                Button(reason) {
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

    var settledText: String {
        switch transaction.state {
        case .pending: "Not settled yet"
        case .reversed: "Reversed"
        case .posted, .unknown: transaction.postedAmountMinor.map(transaction.money) ?? "Not reported"
        }
    }
}
