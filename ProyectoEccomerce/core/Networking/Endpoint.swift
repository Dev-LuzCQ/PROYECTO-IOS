// Endpoint.swift
import Foundation

enum HTTPMethod: String { case GET, POST, PUT, PATCH, DELETE }

struct Endpoint {
    var path: String
    var method: HTTPMethod = .GET
    var query: [URLQueryItem] = []
    var headers: [String:String] = ["Content-Type":"application/json"]
    var body: Data? = nil

    var url: URL {
        let base = AppConfig.apiBaseURL
        precondition(base.host != nil, "API_BASE_URL inválida: \(base.absoluteString)")

        // Une base + path sin duplicar / ni perder host
        var final = base
        let cleanPath = path.hasPrefix("/") ? String(path.dropFirst()) : path
        final.appendPathComponent(cleanPath)

        if !query.isEmpty {
            var c = URLComponents(url: final, resolvingAgainstBaseURL: false)!
            c.queryItems = query
            return c.url!
        }
        return final
    }
}

