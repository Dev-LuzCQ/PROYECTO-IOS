import Foundation

// Request
struct CreateUserRequest: Encodable {
    let nombreUsuario: String
    let email: String
    let contrasenia: String
}

// Response
struct CreateUserResponse: Decodable {
    let mensaje: String
    let object: UserObject?
}

struct UserObject: Decodable {
    let id: Int
    let nombre: String
    let email: String
    let rol: String
    let activo: Bool
    let createdAt: String
    let updatedAt: String
}