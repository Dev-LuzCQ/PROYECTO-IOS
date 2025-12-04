import Foundation
import Combine

final class CreateAccountViewModel: ObservableObject {
    @Published var nombre = ""
    @Published var email = ""
    @Published var password = ""
    @Published var passwordConfirm = ""
    
    @Published var nombreError: String?
    @Published var emailError: String?
    @Published var passwordError: String?
    @Published var passwordConfirmError: String?
    
    @Published var isLoading = false
    @Published var apiError: String?
    @Published var didCreateAccount = false
    @Published var createdEmail: String?
    
    private let service: UserService
    
    init(service: UserService = UserService()) {
        self.service = service
    }
    
    var isFormValid: Bool {
        return nombreError == nil &&
               emailError == nil &&
               passwordError == nil &&
               passwordConfirmError == nil &&
               !nombre.isEmpty &&
               !email.isEmpty &&
               !password.isEmpty &&
               !passwordConfirm.isEmpty
    }
    
    // Validaciones (misma lógica que tenías)
    func validateNombre(_ value: String) {
        if !value.isEmpty && value.rangeOfCharacter(from: .decimalDigits) != nil {
            nombreError = "No tiene que haber numeros"
        } else {
            nombreError = nil
        }
    }
    
    func validateEmail(_ value: String) {
        if !value.isEmpty && !value.contains("@") {
            emailError = "Tiene que poner un correo valido"
        } else {
            emailError = nil
        }
    }
    
    func validatePassword(_ value: String) {
        passwordError = nil
        if !passwordConfirm.isEmpty {
            validatePasswordConfirm(passwordConfirm)
        }
    }
    
    func validatePasswordConfirm(_ value: String) {
        if !value.isEmpty && value != password {
            passwordConfirmError = "Las contraseñas no coinciden"
        } else {
            passwordConfirmError = nil
        }
    }
    
    // Llamada a la API
    @MainActor
    func createAccount() async {
        apiError = nil
        guard isFormValid else {
            apiError = "Por favor completa correctamente el formulario"
            return
        }
        isLoading = true
        let req = CreateUserRequest(nombreUsuario: nombre, email: email, contrasenia: password)
        do {
            let resp = try await service.createUser(req)
            // Si la API devuelve object o un mensaje de éxito:
            if resp.object != nil {
                createdEmail = email
                didCreateAccount = true
            } else {
                apiError = resp.mensaje
            }
        } catch let err as UserServiceError {
            switch err {
            case .invalidURL:
                apiError = "URL inválida"
            case .serverError(let code, _):
                apiError = "Error del servidor (\(code))"
            case .decodingError:
                apiError = "Respuesta inesperada del servidor"
            }
        } catch {
            apiError = error.localizedDescription
        }
        isLoading = false
    }
}