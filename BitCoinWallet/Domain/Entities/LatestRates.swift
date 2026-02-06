import Foundation

/// Latest exchange rates snapshot from the API.
struct LatestRates: Codable {
    let base: String
    let date: Date
    let rates: [String: Decimal]
}
