import Foundation

/// Rates snapshot for a start/end range used to compute changes.
struct FluctuationRates: Codable {
    let base: String
    let startDate: Date
    let endDate: Date
    let startRates: [String: Decimal]
    let endRates: [String: Decimal]
}
