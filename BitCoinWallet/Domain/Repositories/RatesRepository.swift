import Foundation

/// Abstraction for retrieving latest and fluctuation rates.
protocol RatesRepository {
    func fetchLatestRates(
        symbols: [CurrencyCode],
        forceRefresh: Bool
    ) async throws -> LatestRates

    func fetchFluctuationRates(
        symbols: [CurrencyCode],
        startDate: Date,
        endDate: Date,
        forceRefresh: Bool
    ) async throws -> FluctuationRates
}
