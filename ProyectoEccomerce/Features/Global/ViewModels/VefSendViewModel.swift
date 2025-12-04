import Foundation
import Combine

@MainActor
final class VefSendViewModel: ObservableObject {
    // Inputs
    @Published var email: String = ""
    @Published var code: String = "" // esperar 5 dígitos
    
    // Validation / UI
    @Published var emailError: String?
    @Published var codeError: String?
    @Published var isLoading: Bool = false
    @Published var message: String?
    @Published var didVerify: Bool = false
    @Published var didSendCode: Bool = false
    
    private let service: VefSendService
    
    init(service: VefSendService = VefSendService()) {
        self.service = service
    }
    
    // Validaciones simples
    func validateEmail() {
        if email.isEmpty {
            emailError = "El correo es requerido"
        } else if !email.contains("@") {
            emailError = "Correo inválido"
        } else {
            emailError = nil
        }
    }
    
    func validateCode() {
        if code.isEmpty {
            codeError = "El código es requerido"
        } else if code.range(of: #"^\d{5}$"#, options: .regularExpression) == nil {
            codeError = "El código debe tener 5 dígitos"
        } else {
            codeError = nil
        }
    }
    
    // Enviar código al email
    func sendCode() async {
        validateEmail()
        guard emailError == nil else { return }
        isLoading = true
        message = nil
        didSendCode = false

        // Generar código aleatorio de 5 dígitos y asignarlo a la propiedad `code`
        let generated = String(format: "%05d", Int.random(in: 0...99999))
        code = generated

        let req = CodigoRequest(email: email, code: generated) // backend espera code
        do {
            try await service.sendCode(req)
            message = "Código enviado correctamente"
            didSendCode = true
        } catch let err as VefSendServiceError {
            switch err {
            case .invalidURL:
                message = "URL inválida"
            case .serverError(let code, _):
                message = "Error del servidor (\(code))"
            case .decodingError:
                message = "Respuesta inesperada"
            case .apiError(let m):
                message = m
            }
        } catch {
            message = error.localizedDescription
        }
        isLoading = false
    }
    
    // Verificar código
    func verifyCode() async {
        validateEmail()
        validateCode()
        guard emailError == nil, codeError == nil else { return }
        isLoading = true
        message = nil
        didVerify = false
        let req = VerifyCodeRequest(email: email, code: code)
        do {
            let result = try await service.verifyCode(req)
            if result.ok {
                didVerify = true
                message = result.message
            } else {
                message = result.message
            }
        } catch let err as VefSendServiceError {
            switch err {
            case .invalidURL:
                message = "URL inválida"
            case .serverError(let code, _):
                message = "Error del servidor (\(code))"
            case .decodingError:
                message = "Respuesta inesperada"
            case .apiError(let m):
                message = m
            }
        } catch {
            message = error.localizedDescription
        }
        isLoading = false
    }
}