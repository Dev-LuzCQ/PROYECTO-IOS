import UIKit
import GoogleSignIn

final class GoogleSignInService {
    static let shared = GoogleSignInService()
    private let clientID = "609851888135-lfnb0msjcvnnb661n9lbd9d0l27oln8a.apps.googleusercontent.com"
    private let baseURL: URL

    enum GoogleSignInError: Error, LocalizedError {
        case invalidURL
        case serverError(Int, Data?)
        case decodingError(Error)
        case unknown(Error)
        case noIDToken

        var errorDescription: String? {
            switch self {
            case .invalidURL: return "URL inválida"
            case .serverError(let code, _): return "Error del servidor: \(code)"
            case .decodingError: return "Error al procesar respuesta"
            case .unknown(let e): return e.localizedDescription
            case .noIDToken: return "No se pudo obtener el token de Google"
            }
        }
    }

    private init() {
        if let str = Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String,
           let url = URL(string: str) {
            self.baseURL = url
        } else {
            self.baseURL = URL(string: "http://localhost:8080")!
        }
    }

    func signIn(presenting viewController: UIViewController) async throws -> GoogleLoginResponse {
        // 1. Get Google ID Token
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config

        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: viewController)

        guard let idToken = result.user.idToken?.tokenString else {
            throw GoogleSignInError.noIDToken
        }

        // 2. Send to backend API
        return try await authenticateWithBackend(credential: idToken)
    }

    private func authenticateWithBackend(credential: String) async throws -> GoogleLoginResponse {
        guard let url = URL(string: "/google-login", relativeTo: baseURL) else {
            throw GoogleSignInError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: String] = [
            "credential": credential,
            "clientId": clientID
        ]
        request.httpBody = try? JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw GoogleSignInError.invalidURL
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw GoogleSignInError.serverError(httpResponse.statusCode, data)
        }

        do {
            let decoder = JSONDecoder()
            return try decoder.decode(GoogleLoginResponse.self, from: data)
        } catch {
            throw GoogleSignInError.decodingError(error)
        }
    }

    func signOut() {
        GIDSignIn.sharedInstance.signOut()
    }
}