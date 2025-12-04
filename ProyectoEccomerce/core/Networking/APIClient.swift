import Foundation

protocol APIClient {
    func send<T: Decodable>(_ endpoint: Endpoint, decoder: JSONDecoder) async throws -> T
}

struct DefaultAPIClient: APIClient {
    func send<T: Decodable>(_ endpoint: Endpoint,
                            decoder: JSONDecoder = .apiWithFractionalISO8601) async throws -> T {
        let req = URLRequest(endpoint: endpoint)
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard let http = resp as? HTTPURLResponse else { throw APIError.invalidResponse }
            guard 200..<300 ~= http.statusCode else { throw APIError.status(http.statusCode, data) }
            return try decoder.decode(T.self, from: data)
        } catch let e as DecodingError { throw APIError.decoding(e) }
          catch { throw APIError.network(error) }
    }
}

