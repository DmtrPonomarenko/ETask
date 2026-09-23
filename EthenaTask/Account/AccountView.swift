//
//  AccountView.swift
//  EthenaTask
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import SwiftUI

struct AccountView: View {
    @State var store: AccountStore

    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
            .task { await store.load() }
    }
}

#Preview {
    CompositionRoot.accountView()
}
