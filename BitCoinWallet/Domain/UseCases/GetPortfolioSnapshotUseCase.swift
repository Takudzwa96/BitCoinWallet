import Foundation

/// Domain model representing the latest portfolio valuation and changes.
struct PortfolioSnapshot {
    let amountBTC: Decimal
    let latestRates: [CurrencyCode: Decimal]
    let changeDirections: [CurrencyCode: ChangeDirection]
}

/// Use case that loads latest rates and daily changes for the portfolio.
final class GetPortfolioSnapshotUseCase {
    private let repository: RatesRepository
    private let calendar: Calendar

    init(repository: RatesRepository, calendar: Calendar = .current) {
        self.repository = repository
        self.calendar = calendar
    }

    /// Loads rates and returns a computed snapshot for the given BTC amount.
    func execute(amountBTC: Decimal, forceRefresh: Bool) async throws -> PortfolioSnapshot {
        let symbols: [CurrencyCode] = [.btc, .zar, .usd, .aud]
        let latest = try await repository.fetchLatestRates(symbols: symbols, forceRefresh: forceRefresh)
        let (startDate, endDate) = makeYesterdayRange()

        let latestBTC = mapRatesToBTC(base: latest.base, rates: latest.rates, symbols: symbols)
        var changes: [CurrencyCode: ChangeDirection] = symbols.reduce(into: [:]) { result, symbol in
            result[symbol] = .flat
        }

        if let fluctuation = try? await repository.fetchFluctuationRates(
            symbols: symbols,
            startDate: startDate,
            endDate: endDate,
            forceRefresh: forceRefresh
        ) {
            let startBTC = mapRatesToBTC(base: fluctuation.base, rates: fluctuation.startRates, symbols: symbols)
            let endBTC = mapRatesToBTC(base: fluctuation.base, rates: fluctuation.endRates, symbols: symbols)

            for symbol in symbols {
                let start = startBTC[symbol] ?? 0
                let end = endBTC[symbol] ?? 0
                if end > start {
                    changes[symbol] = .up
                } else if end < start {
                    changes[symbol] = .down
                } else {
                    changes[symbol] = .flat
                }
            }
        }

        return PortfolioSnapshot(
            amountBTC: amountBTC,
            latestRates: latestBTC,
            changeDirections: changes
        )
    }

    /// Calculates a stable two-day window for daily fluctuation queries.
    private func makeYesterdayRange() -> (Date, Date) {
        let now = Date()
        let endDate = calendar.startOfDay(for: calendar.date(byAdding: .day, value: -1, to: now) ?? now)
        let startDate = calendar.startOfDay(for: calendar.date(byAdding: .day, value: -2, to: now) ?? endDate)
        return (startDate, endDate)
    }

    /// Normalizes rates into BTC-based values, regardless of API base.
    private func mapRatesToBTC(
        base: String,
        rates: [String: Decimal],
        symbols: [CurrencyCode]
    ) -> [CurrencyCode: Decimal] {
        var mapped: [CurrencyCode: Decimal] = [:]
        if base.uppercased() == CurrencyCode.btc.rawValue {
            for symbol in symbols {
                if symbol == .btc {
                    mapped[symbol] = 1
                } else if let value = rates[symbol.rawValue] {
                    mapped[symbol] = value
                }
            }
            return mapped
        }

        guard let btcRate = rates[CurrencyCode.btc.rawValue], btcRate != 0 else {
            return mapped
        }

        for symbol in symbols {
            if symbol == .btc {
                mapped[symbol] = 1
            } else if let rate = rates[symbol.rawValue] {
                mapped[symbol] = rate / btcRate
            }
        }
        return mapped
    }
}
