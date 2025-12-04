import Foundation

struct GoogleLoginResponse: Codable {
    let accessToken: String
    let email: String
    let name: String
    let username: String
    let roles: String
}
