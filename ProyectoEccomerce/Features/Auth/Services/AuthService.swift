import Foundation

final class AuthService {
    let baseURL: URL

    private static func defaultBaseURL() -> URL {
        if let str = Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String,
           let url = URL(string: str) {
            return url
        }
        // fallback seguro
        return URL(string: "http://localhost:8080")!
    }

    init(baseURL: URL = AuthService.defaultBaseURL()) {
        self.baseURL = baseURL
    }

    enum AuthError: Error {
        case invalidURL
        case serverError(Int, Data?)
        case decodingError(Error)
        case unknown(Error)
    }

    func login(username: String,
               password: String,
               grantType: String = "password",
               withRefreshToken: Bool = true,
               completion: @escaping (Result<TokenResponse, AuthError>) -> Void) {

        guard let url = URL(string: "/token", relativeTo: baseURL) else {
            completion(.failure(.invalidURL)); return
        }

        var components = URLComponents()
        components.queryItems = [
            URLQueryItem(name: "username", value: username),
            URLQueryItem(name: "password", value: password),
            URLQueryItem(name: "grantType", value: grantType),
            URLQueryItem(name: "withRefreshToken", value: withRefreshToken ? "true" : "false")
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded; charset=utf-8", forHTTPHeaderField: "Content-Type")
        request.httpBody = components.percentEncodedQuery?.data(using: .utf8)

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(.unknown(error))); return
            }
            guard let http = response as? HTTPURLResponse else {
                completion(.failure(.invalidURL)); return
            }
            guard (200...299).contains(http.statusCode), let data = data else {
                completion(.failure(.serverError(http.statusCode, data))); return
            }
            do {
                let decoder = JSONDecoder()
                let token = try decoder.decode(TokenResponse.self, from: data)
                completion(.success(token))
            } catch {
                completion(.failure(.decodingError(error)))
            }
        }
        task.resume()
    }
}