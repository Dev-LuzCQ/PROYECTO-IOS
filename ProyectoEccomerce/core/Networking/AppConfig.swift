import Foundation

enum AppConfig {
    static let apiBaseURLString: String =
      Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String ?? ""
    static var apiBaseURL: URL { URL(string: apiBaseURLString)! }
}

