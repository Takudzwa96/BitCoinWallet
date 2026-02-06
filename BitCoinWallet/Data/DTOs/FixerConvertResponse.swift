import Foundation

/// DTO for the Fixer convert endpoint response.
struct FixerConvertResponse: Decodable {
    let success: Bool
    let date: Date
    let result: Decimal
}
