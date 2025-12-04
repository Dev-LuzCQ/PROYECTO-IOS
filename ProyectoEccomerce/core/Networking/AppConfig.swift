import Foundation

enum AppConfig {
    static let apiBaseURLString =
        Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String ?? ""

    static var apiBaseURL: URL {
        guard let url = URL(string: apiBaseURLString), url.scheme != nil, url.host != nil else {
            fatalError("API_BASE_URL inválida: \(apiBaseURLString)")
        }
        return url
    }
}
