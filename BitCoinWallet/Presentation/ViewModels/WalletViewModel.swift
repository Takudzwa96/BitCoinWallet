import Foundation
import SwiftUI

/// View model driving the wallet screen UI state.
@MainActor
final class WalletViewModel: ObservableObject {
    @Published var bitcoinAmountText: String
    @Published var rows: [CurrencyRowViewData] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var lastUpdatedText: String = "—"

    private let amountStore: BitcoinAmountStore
    private let useCase: GetPortfolioSnapshotUseCase
    private let formatter: NumberFormatter
    private var latestSnapshot: PortfolioSnapshot?

    init(
        amountStore: BitcoinAmountStore,
        useCase: GetPortfolioSnapshotUseCase,
        formatter: NumberFormatter = .bitcoinInput
    ) {
        self.amountStore = amountStore
        self.useCase = useCase
        self.formatter = formatter

        let storedAmount = amountStore.loadAmount()
        self.bitcoinAmountText = formatter.string(from: storedAmount as NSDecimalNumber) ?? "0"
    }

    /// Triggers the initial load when the screen appears.
    func onAppear() {
        if rows.isEmpty {
            Task { await refresh(forceRefresh: false) }
        }
    }

    /// Refreshes rates and updates UI state.
    func refresh(forceRefresh: Bool) async {
        isLoading = true
        errorMessage = nil
        let amount = parsedAmount()
        do {
            let snapshot = try await useCase.execute(amountBTC: amount, forceRefresh: forceRefresh)
            latestSnapshot = snapshot
            rows = makeRows(from: snapshot)
            lastUpdatedText = DateFormatter.relativeTime.string(from: Date())
        } catch {
            errorMessage = "Unable to fetch rates. Please try again later."
        }
        isLoading = false
    }

    /// Updates the BTC input, persists it, and recalculates view rows.
    func updateAmountText(_ newValue: String) {
        let filtered = newValue.filteredDecimalInput()
        if filtered != bitcoinAmountText {
            bitcoinAmountText = filtered
        }
        let amount = parsedAmount()
        amountStore.saveAmount(amount)
        if let snapshot = latestSnapshot {
            rows = makeRows(from: snapshot, overrideAmount: amount)
        }
    }

    /// Parses the BTC amount from the current text field value.
    private func parsedAmount() -> Decimal {
        Decimal(string: bitcoinAmountText) ?? 0
    }

    /// Formats portfolio values for display across supported currencies.
    private func makeRows(from snapshot: PortfolioSnapshot, overrideAmount: Decimal? = nil) -> [CurrencyRowViewData] {
        let amount = overrideAmount ?? snapshot.amountBTC
        let symbols: [CurrencyCode] = [.btc, .zar, .usd, .aud]
        return symbols.compactMap { code in
            let rate = snapshot.latestRates[code] ?? (code == .btc ? 1 : 0)
            let value = amount * rate
            let formatted = NumberFormatter.currencyValue(for: code, value: value)
            let change = snapshot.changeDirections[code] ?? .flat
            return CurrencyRowViewData(code: code, formattedValue: formatted, changeDirection: change)
        }
    }
}

extension NumberFormatter {
    static let bitcoinInput: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.locale = Locale.current
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 8
        formatter.minimumFractionDigits = 0
        formatter.usesGroupingSeparator = false
        return formatter
    }()

    static func currencyValue(for code: CurrencyCode, value: Decimal) -> String {
        if code == .btc {
            let formatter = NumberFormatter()
            formatter.locale = Locale.current
            formatter.numberStyle = .decimal
            formatter.maximumFractionDigits = 8
            formatter.minimumFractionDigits = 0
            formatter.usesGroupingSeparator = true
            return formatter.string(from: value as NSDecimalNumber) ?? "0"
        }
        let formatter = NumberFormatter()
        formatter.locale = Locale.current
        formatter.numberStyle = .currency
        formatter.currencyCode = code.rawValue
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        return formatter.string(from: value as NSDecimalNumber) ?? "0"
    }
}

extension DateFormatter {
    static let relativeTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}

extension String {
    func filteredDecimalInput() -> String {
        let separators = CharacterSet(charactersIn: ".")
        let allowed = CharacterSet.decimalDigits.union(separators)
        var filtered = String(unicodeScalars.filter { allowed.contains($0) })
        let parts = filtered.split(separator: ".", omittingEmptySubsequences: false)
        if parts.count > 2 {
            filtered = parts.prefix(2).joined(separator: ".")
        }
        return filtered
    }
}
