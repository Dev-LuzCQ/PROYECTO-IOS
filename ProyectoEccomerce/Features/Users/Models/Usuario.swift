import Foundation

struct Usuario: Identifiable, Decodable, Hashable {
    let id: Int
    let nombre: String
    let email: String
    let rol: String
    let activo: Bool
    let createdAt: Date
    let updatedAt: Date
}

struct UsuariosPage: Decodable {
    let data: [Usuario]
    let totalElements: Int
    let totalPages: Int
    let pageNumber: Int
    let prev: Int?
    let next: Int?
    let empty: Bool
}

struct UsuariosResponse: Decodable {
    let mensaje: String
    let object: UsuariosPage
}

