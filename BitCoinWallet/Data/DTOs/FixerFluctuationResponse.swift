import Foundation

/// DTO for the Fixer fluctuation endpoint response.
struct FixerFluctuationResponse: Decodable {
    let success: Bool
    let base: String
    let startDate: Date
    let endDate: Date
    let rates: [String: FixerFluctuationRate]

    enum CodingKeys: String, CodingKey {
        case success
        case base
        case startDate = "start_date"
        case endDate = "end_date"
        case rates
    }
}

/// DTO for a single currency's start/end rate pair.
struct FixerFluctuationRate: Decodable {
    let startRate: Decimal
    let endRate: Decimal

    enum CodingKeys: String, CodingKey {
        case startRate = "start_rate"
        case endRate = "end_rate"
    }
}
