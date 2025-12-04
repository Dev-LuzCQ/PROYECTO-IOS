import Foundation

struct TokenResponse: Codable {
    let accessToken: String
    let refreshToken: String
}