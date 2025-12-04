import Foundation

enum HTTPMethod: String { case GET, POST, PUT, PATCH, DELETE }

struct Endpoint {
    var path: String
    var method: HTTPMethod = .GET
    var query: [URLQueryItem] = []
    var headers: [String:String] = ["Content-Type":"application/json"]
    var body: Data? = nil

    var url: URL {
        var comps = URLComponents(url: AppConfig.apiBaseURL, resolvingAgainstBaseURL: false)!
        comps.path = AppConfig.apiBaseURL.path.appending(path)
        comps.queryItems = query.isEmpty ? nil : query
        return comps.url!
    }
}
