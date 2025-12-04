import Foundation

enum UserServiceError: Error {
    case invalidURL
    case serverError(statusCode: Int, data: Data?)
    case decodingError
}

final class UserService {
    private let baseURL = "http://localhost:8080/api/v1/usuarios"
    
    func createUser(_ request: CreateUserRequest) async throws -> CreateUserResponse {
        guard let url = URL(string: "\(baseURL)/create") else {
            throw UserServiceError.invalidURL
        }
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try JSONEncoder().encode(request)
        
        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw UserServiceError.serverError(statusCode: http.statusCode, data: data)
        }
        do {
            let decoded = try JSONDecoder().decode(CreateUserResponse.self, from: data)
            return decoded
        } catch {
            throw UserServiceError.decodingError
        }
    }
}