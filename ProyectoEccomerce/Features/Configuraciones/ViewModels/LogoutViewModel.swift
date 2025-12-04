import Foundation
import Combine

final class LogoutViewModel: ObservableObject {
    @Published var isLoggingOut: Bool = false
    @Published var didLogout: Bool = false
    @Published var errorMessage: String?

    func logout() {
        isLoggingOut = true
        errorMessage = nil

        // Lee token (opcional) antes de borrar
        let access = KeychainHelper.shared.read(service: "com.tuapp.auth", account: "accessToken")
        let refresh = KeychainHelper.shared.read(service: "com.tuapp.auth", account: "refreshToken")
        // Si quieres, puedes llamar a un endpoint revoke aquí usando `access`

        DispatchQueue.global(qos: .userInitiated).async {
            KeychainHelper.shared.delete(service: "com.tuapp.auth", account: "accessToken")
            KeychainHelper.shared.delete(service: "com.tuapp.auth", account: "refreshToken")

            DispatchQueue.main.async {
                self.isLoggingOut = false
                self.didLogout = true
            }
        }
    }
}