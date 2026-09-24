//
//  StaleBanner.swift
//  EthenaTask
//
//  Created by Dmitry Ponomarenko on 24.09.2026.
//

import SwiftUI

struct StaleBanner: View {
    let fetchedAt: Date
    let isRefreshing: Bool
    let retry: () async -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark")
                .font(.title3)
                .foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 2) {
                Text(isRefreshing ? "Refreshing…" : "Couldn't refresh")
                    .font(.subheadline.weight(.semibold))
                Text("Showing data from \(fetchedAt, format: .dateTime.hour().minute())")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if isRefreshing {
                ProgressView()
            } else {
                Button("Retry") { Task { await retry() } }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
            }
        }
        .listRowBackground(Color.orange.opacity(0.12))
    }
}
