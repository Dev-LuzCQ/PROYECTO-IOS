import Foundation

// Request para enviar código (5 dígitos)
struct CodigoRequest: Codable {
    let email: String
    let code: String
}

// Request para verificar código
struct VerifyCodeRequest: Codable {
    let email: String
    let code: String
}

// Resultado estándar devuelto por /verificar-codigo
struct ApiResult: Codable {
    let ok: Bool
    let message: String
}