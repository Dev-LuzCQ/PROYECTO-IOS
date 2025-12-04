import Foundation
import Combine

final class AuthViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isAuthenticated = false

    private let service: AuthService
    private var cancellables = Set<AnyCancellable>()

    init(service: AuthService = AuthService()) {
        self.service = service
    }

    func login(username: String, password: String) {
        isLoading = true
        errorMessage = nil

        service.login(username: username, password: password) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                print(result)
                switch result {
                case .success(let token):
                    // Guardar tokens en Keychain
                    KeychainHelper.shared.save(token.accessToken, service: "com.tuapp.auth", account: "accessToken")
                    KeychainHelper.shared.save(token.refreshToken, service: "com.tuapp.auth", account: "refreshToken")
                    self?.isAuthenticated = true
                case .failure(let err):
                    self?.errorMessage = Self.describe(err)
                }
            }
        }
    }

    @MainActor
    func loginWithGoogle(response: GoogleLoginResponse) {
        // Guardar el access token en Keychain
        KeychainHelper.shared.save(response.accessToken, service: "com.tuapp.auth", account: "accessToken")
        // Google login no devuelve refreshToken en tu backend, pero podríamos guardarlo vacío o solo el accessToken
        KeychainHelper.shared.save("", service: "com.tuapp.auth", account: "refreshToken")

        isAuthenticated = true
        errorMessage = nil
    }

    func logout() {
        KeychainHelper.shared.delete(service: "com.tuapp.auth", account: "accessToken")
        KeychainHelper.shared.delete(service: "com.tuapp.auth", account: "refreshToken")
        GoogleSignInService.shared.signOut()
        isAuthenticated = false
    }

    static func describe(_ error: AuthService.AuthError) -> String {
        switch error {
        case .invalidURL: return "URL inválida"
        case .serverError(let code, _): return "Error servidor: \(code)"
        case .decodingError: return "Respuesta inválida"
        case .unknown(let e): return e.localizedDescription
        }
    }
}
