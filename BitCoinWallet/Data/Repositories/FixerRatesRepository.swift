import Foundation

/// Repository that fetches rates from Fixer and caches responses to reduce API calls.
final class FixerRatesRepository: RatesRepository {
    private let client: FixerAPIClient
    private let cache: RatesCacheStore
    private let calendar: Calendar

    init(
        client: FixerAPIClient,
        cache: RatesCacheStore = RatesCacheStore(),
        calendar: Calendar = .current
    ) {
        self.client = client
        self.cache = cache
        self.calendar = calendar
    }

    func fetchLatestRates(
        symbols: [CurrencyCode],
        forceRefresh: Bool
    ) async throws -> LatestRates {
        if !forceRefresh,
           let cached = cache.loadLatest(),
           let savedAt = cache.latestSavedAt(),
           isFresh(date: savedAt, minutes: 30) {
            return cached
        }

        do {
            let symbolList = symbols.filter { $0 != .btc }.map { $0.rawValue }.joined(separator: ",")
            let response: FixerLatestResponse = try await client.get("latest", query: [
                URLQueryItem(name: "symbols", value: symbolList),
                URLQueryItem(name: "base", value: CurrencyCode.btc.rawValue)
            ])

            var rates = response.rates
            rates[CurrencyCode.btc.rawValue] = 1
            let latest = LatestRates(base: response.base, date: response.date, rates: rates)
            cache.saveLatest(latest)
            return latest
        } catch {
            if let cached = cache.loadLatest() {
                return cached
            }
            throw error
        }
    }

    func fetchFluctuationRates(
        symbols: [CurrencyCode],
        startDate: Date,
        endDate: Date,
        forceRefresh: Bool
    ) async throws -> FluctuationRates {
        if !forceRefresh,
           let cached = cache.loadFluctuation(),
           let savedAt = cache.fluctuationSavedAt(),
           isFresh(date: savedAt, minutes: 720),
           sameDay(cached.startDate, startDate) && sameDay(cached.endDate, endDate) {
            return cached
        }

        do {
            let formatter = DateFormatter.fixerDate
            let symbolList = symbols.filter { $0 != .btc }.map { $0.rawValue }.joined(separator: ",")
            let response: FixerFluctuationResponse = try await client.get("fluctuation", query: [
                URLQueryItem(name: "start_date", value: formatter.string(from: startDate)),
                URLQueryItem(name: "end_date", value: formatter.string(from: endDate)),
                URLQueryItem(name: "base", value: CurrencyCode.btc.rawValue),
                URLQueryItem(name: "symbols", value: symbolList)
            ])

            var startRates: [String: Decimal] = [CurrencyCode.btc.rawValue: 1]
            var endRates: [String: Decimal] = [CurrencyCode.btc.rawValue: 1]
            response.rates.forEach { key, value in
                startRates[key] = value.startRate
                endRates[key] = value.endRate
            }

            let fluctuation = FluctuationRates(
                base: response.base,
                startDate: response.startDate,
                endDate: response.endDate,
                startRates: startRates,
                endRates: endRates
            )
            cache.saveFluctuation(fluctuation)
            return fluctuation
        } catch {
            if let cached = cache.loadFluctuation() {
                return cached
            }
            throw error
        }
    }

    /// Returns true when cached data is within the freshness window.
    private func isFresh(date: Date, minutes: Int) -> Bool {
        guard let cutoff = calendar.date(byAdding: .minute, value: -minutes, to: Date()) else {
            return false
        }
        return date >= cutoff
    }

    private func sameDay(_ lhs: Date, _ rhs: Date) -> Bool {
        calendar.isDate(lhs, inSameDayAs: rhs)
    }

    /// Fetches BTC conversion rates for all target currencies.
    private func fetchRates(
        symbols: [CurrencyCode],
        date: Date?
    ) async throws -> [String: Decimal] {
        var rates: [String: Decimal] = [:]
        rates[CurrencyCode.btc.rawValue] = 1

        let targets = symbols.filter { $0 != .btc }
        try await withThrowingTaskGroup(of: (CurrencyCode, Decimal).self) { group in
            for target in targets {
                group.addTask { [weak self] in
                    guard let self else {
                        return (target, 0)
                    }
                    let value = try await self.fetchConvertRate(to: target, date: date)
                    return (target, value)
                }
            }

            for try await (code, value) in group {
                rates[code.rawValue] = value
            }
        }

        return rates
    }

    /// Converts 1 BTC to the requested currency (optionally on a historical date).
    private func fetchConvertRate(to currency: CurrencyCode, date: Date?) async throws -> Decimal {
        var query: [URLQueryItem] = [
            URLQueryItem(name: "to", value: currency.rawValue),
            URLQueryItem(name: "from", value: CurrencyCode.btc.rawValue),
            URLQueryItem(name: "amount", value: "1")
        ]
        if let date {
            query.append(URLQueryItem(name: "date", value: DateFormatter.fixerDate.string(from: date)))
        }
        let response: FixerConvertResponse = try await client.get("convert", query: query)
        return response.result
    }
}
