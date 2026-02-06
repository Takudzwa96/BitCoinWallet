import Foundation

/// Errors surfaced by the Fixer API client.
enum FixerAPIError: Error {
    case invalidURL
    case invalidResponse
    case apiError(message: String)
}

/// Lightweight HTTP client for Fixer endpoints.
final class FixerAPIClient {
    private let baseURL: URL
    private let apiKey: String
    private let session: URLSession

    init(
        baseURL: URL = URL(string: "https://api.apilayer.com/exchangerates_data")!,
        apiKey: String,
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.apiKey = apiKey
        self.session = session
    }

    /// Performs a GET request and decodes the response into the requested type.
    func get<T: Decodable>(_ path: String, query: [URLQueryItem]) async throws -> T {
        guard var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false) else {
            throw FixerAPIError.invalidURL
        }
        components.queryItems = query
        guard let url = components.url else {
            throw FixerAPIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "apikey")

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, 200..<300 ~= http.statusCode else {
            throw FixerAPIError.invalidResponse
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .formatted(DateFormatter.fixerDate)
        if let apiError = try? decoder.decode(FixerAPIErrorResponse.self, from: data),
           apiError.success == false {
            throw FixerAPIError.apiError(message: apiError.error?.info ?? "Unknown error")
        }

        return try decoder.decode(T.self, from: data)
    }
}

/// DTO for API error payloads.
struct FixerAPIErrorResponse: Decodable {
    let success: Bool?
    let error: FixerAPIErrorDetails?
}

/// DTO for API error details.
struct FixerAPIErrorDetails: Decodable {
    let info: String?
}

extension DateFormatter {
    static let fixerDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}
