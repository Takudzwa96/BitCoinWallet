import Foundation

/// DTO for the Fixer latest endpoint response.
struct FixerLatestResponse: Decodable {
    let success: Bool
    let timestamp: TimeInterval?
    let base: String
    let date: Date
    let rates: [String: Decimal]
}
