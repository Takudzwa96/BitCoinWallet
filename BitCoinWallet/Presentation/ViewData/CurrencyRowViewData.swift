import Foundation

/// Display model for a currency row in the list.
struct CurrencyRowViewData: Identifiable {
    let id = UUID()
    let code: CurrencyCode
    let formattedValue: String
    let changeDirection: ChangeDirection
}
