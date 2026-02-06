import Foundation

/// Persists the user's BTC amount using UserDefaults.
final class BitcoinAmountStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func loadAmount() -> Decimal {
        if let stored = defaults.string(forKey: Keys.amountBTC),
           let value = Decimal(string: stored) {
            return value
        }
        return 0
    }

    func saveAmount(_ amount: Decimal) {
        defaults.set(amount.description, forKey: Keys.amountBTC)
    }

    private enum Keys {
        static let amountBTC = "wallet.amountBTC"
    }
}
