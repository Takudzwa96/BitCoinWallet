//
//  BitCoinWalletTests.swift
//  BitCoinWalletTests
//
//  Created by Takudzwa Raisi on 2026/02/05.
//

import Foundation
import Testing
@testable import BitCoinWallet

struct GetPortfolioSnapshotUseCaseTests {
    @Test func mapsRatesToBTCAndChangeDirections() async throws {
        let latest = LatestRates(
            base: "USD",
            date: Date(),
            rates: [
                "BTC": decimal("2"),
                "USD": decimal("2"),
                "ZAR": decimal("6"),
                "AUD": decimal("10")
            ]
        )
        let fluctuation = FluctuationRates(
            base: "USD",
            startDate: Date().addingTimeInterval(-86400),
            endDate: Date(),
            startRates: [
                "BTC": decimal("2"),
                "USD": decimal("2"),
                "ZAR": decimal("4"),
                "AUD": decimal("8")
            ],
            endRates: [
                "BTC": decimal("2"),
                "USD": decimal("2"),
                "ZAR": decimal("6"),
                "AUD": decimal("4")
            ]
        )

        let repository = MockRatesRepository(latest: latest, fluctuation: fluctuation)
        let useCase = GetPortfolioSnapshotUseCase(repository: repository)
        let snapshot = try await useCase.execute(amountBTC: decimal("1"), forceRefresh: false)

        #expect(snapshot.latestRates[.btc] == decimal("1"))
        #expect(snapshot.latestRates[.usd] == decimal("1"))
        #expect(snapshot.latestRates[.zar] == decimal("3"))
        #expect(snapshot.latestRates[.aud] == decimal("5"))
        #expect(snapshot.changeDirections[.zar] == .up)
        #expect(snapshot.changeDirections[.aud] == .down)
        #expect(snapshot.changeDirections[.usd] == .flat)
        #expect(snapshot.changeDirections[.btc] == .flat)
    }
}

struct WalletViewModelTests {
    @MainActor @Test func filtersNumericInputAndPersists() async throws {
        let suiteName = "WalletViewModelTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        let store = BitcoinAmountStore(defaults: defaults)
        let repository = MockRatesRepository(
            latest: LatestRates(
                base: "BTC",
                date: Date(),
                rates: [
                    "BTC": decimal("1"),
                    "USD": decimal("2"),
                    "ZAR": decimal("3"),
                    "AUD": decimal("4")
                ]
            ),
            fluctuation: FluctuationRates(
                base: "BTC",
                startDate: Date().addingTimeInterval(-86400),
                endDate: Date(),
                startRates: [
                    "BTC": decimal("1"),
                    "USD": decimal("2"),
                    "ZAR": decimal("3"),
                    "AUD": decimal("4")
                ],
                endRates: [
                    "BTC": decimal("1"),
                    "USD": decimal("2"),
                    "ZAR": decimal("3"),
                    "AUD": decimal("4")
                ]
            )
        )
        let useCase = GetPortfolioSnapshotUseCase(repository: repository)
        let viewModel = WalletViewModel(amountStore: store, useCase: useCase)

        viewModel.updateAmountText("1a2.3.4")

        #expect(viewModel.bitcoinAmountText == "12.3")
        #expect(store.loadAmount() == decimal("12.3"))
    }
}

private struct MockRatesRepository: RatesRepository {
    let latest: LatestRates
    let fluctuation: FluctuationRates

    func fetchLatestRates(
        symbols: [CurrencyCode],
        forceRefresh: Bool
    ) async throws -> LatestRates {
        latest
    }

    func fetchFluctuationRates(
        symbols: [CurrencyCode],
        startDate: Date,
        endDate: Date,
        forceRefresh: Bool
    ) async throws -> FluctuationRates {
        fluctuation
    }
}

private func decimal(_ value: String) -> Decimal {
    Decimal(string: value) ?? 0
}
