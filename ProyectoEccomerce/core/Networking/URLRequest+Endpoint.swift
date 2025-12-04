import Foundation

extension URLRequest {
    init(endpoint e: Endpoint) {
        self.init(url: e.url)
        httpMethod = e.method.rawValue
        allHTTPHeaderFields = e.headers
        httpBody = e.body
        timeoutInterval = 30
    }
}

