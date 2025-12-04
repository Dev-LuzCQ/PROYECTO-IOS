import Foundation

enum APIError: Error, LocalizedError {
    case invalidResponse, status(Int, Data), decoding(Error), network(Error)
    var errorDescription: String? {
        switch self {
        case .invalidResponse: return "Respuesta inválida"
        case .status(let c, _): return "Error HTTP \(c)"
        case .decoding: return "No se pudo decodificar la respuesta"
        case .network(let e): return e.localizedDescription
        }
    }
}
