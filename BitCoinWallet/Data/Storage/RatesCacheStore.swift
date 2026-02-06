import Foundation

/// Stores cached rate responses to limit API calls.
final class RatesCacheStore {
    private let defaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        decoder.dateDecodingStrategy = .iso8601
        encoder.dateEncodingStrategy = .iso8601
    }

    func saveLatest(_ latest: LatestRates) {
        guard let data = try? encoder.encode(latest) else { return }
        defaults.set(data, forKey: Keys.latestRates)
        defaults.set(Date(), forKey: Keys.latestRatesSavedAt)
    }

    func loadLatest() -> LatestRates? {
        guard let data = defaults.data(forKey: Keys.latestRates),
              let latest = try? decoder.decode(LatestRates.self, from: data) else {
            return nil
        }
        return latest
    }

    func latestSavedAt() -> Date? {
        defaults.object(forKey: Keys.latestRatesSavedAt) as? Date
    }

    func saveFluctuation(_ fluctuation: FluctuationRates) {
        guard let data = try? encoder.encode(fluctuation) else { return }
        defaults.set(data, forKey: Keys.fluctuationRates)
        defaults.set(Date(), forKey: Keys.fluctuationRatesSavedAt)
    }

    func loadFluctuation() -> FluctuationRates? {
        guard let data = defaults.data(forKey: Keys.fluctuationRates),
              let fluctuation = try? decoder.decode(FluctuationRates.self, from: data) else {
            return nil
        }
        return fluctuation
    }

    func fluctuationSavedAt() -> Date? {
        defaults.object(forKey: Keys.fluctuationRatesSavedAt) as? Date
    }

    private enum Keys {
        static let latestRates = "cache.latestRates"
        static let latestRatesSavedAt = "cache.latestRatesSavedAt"
        static let fluctuationRates = "cache.fluctuationRates"
        static let fluctuationRatesSavedAt = "cache.fluctuationRatesSavedAt"
    }
}
