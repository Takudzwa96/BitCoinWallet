import Foundation

/// Supported currency codes for the wallet.
enum CurrencyCode: String, CaseIterable, Codable {
    case btc = "BTC"
    case zar = "ZAR"
    case usd = "USD"
    case aud = "AUD"

    var displayName: String {
        rawValue
    }

    var isBaseBitcoin: Bool {
        self == .btc
    }
}
