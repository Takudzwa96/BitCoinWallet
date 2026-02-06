//
//  BitCoinWalletApp.swift
//  BitCoinWallet
//
//  Created by Takudzwa Raisi on 2026/02/05.
//

import SwiftUI

/// Application entry point.
@main
struct BitCoinWalletApp: App {
    private let container = AppContainer()

    var body: some Scene {
        WindowGroup {
            RootView(viewModel: container.makeWalletViewModel())
        }
    }
}

/// Simple dependency container for composition.
final class AppContainer {
    private let apiKey: String = {
        let key = Bundle.main.object(forInfoDictionaryKey: "FIXER_API_KEY") as? String ?? ""
        return key
    }()

    /// Builds a fully wired wallet view model.
    @MainActor func makeWalletViewModel() -> WalletViewModel {
        let client = FixerAPIClient(apiKey: apiKey)
        let repository = FixerRatesRepository(client: client)
        let useCase = GetPortfolioSnapshotUseCase(repository: repository)
        let amountStore = BitcoinAmountStore()
        return WalletViewModel(amountStore: amountStore, useCase: useCase)
    }
}
