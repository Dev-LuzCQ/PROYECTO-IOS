import Foundation

enum VefSendServiceError: Error {
    case invalidURL
    case serverError(statusCode: Int, data: Data?)
    case decodingError
    case apiError(message: String)
}

final class VefSendService {
    private var baseURL: String {
        if let str = Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String {
            // Normalizar y añadir el prefijo /api/v1 sin duplicar barras
            let trimmed = str.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            return trimmed + "/api/v1"
        }
        return "http://localhost:8080/api/v1"
    }
    
    private func url(for path: String) -> URL? {
        // path debe comenzar con "/" (por convención los usamos así abajo)
        let full = baseURL + path
        return URL(string: full)
    }
    
    // POST /enviar-codigo-verificacion
    func sendCode(_ request: CodigoRequest) async throws {
        guard let url = url(for: "/enviar-codigo-verificacion") else {
            throw VefSendServiceError.invalidURL
        }
        var urlReq = URLRequest(url: url)
        urlReq.httpMethod = "POST"
        urlReq.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlReq.httpBody = try JSONEncoder().encode(request)
        
        // ...existing code...
        let (data, response) = try await URLSession.shared.data(for: urlReq)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            // si el servidor responde con cuerpo, intentar obtener mensaje plano
            if !data.isEmpty, let str = String(data: data, encoding: .utf8), !str.isEmpty {
                throw VefSendServiceError.apiError(message: str)
            }
            throw VefSendServiceError.serverError(statusCode: http.statusCode, data: data)
        }
        // 2xx -> success (API define 200 sin body)
    }
    
    // POST /verificar-codigo -> ApiResult
    func verifyCode(_ request: VerifyCodeRequest) async throws -> ApiResult {
        guard let url = url(for: "/verificar-codigo") else {
            throw VefSendServiceError.invalidURL
        }
        var urlReq = URLRequest(url: url)
        urlReq.httpMethod = "POST"
        urlReq.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlReq.httpBody = try JSONEncoder().encode(request)
        
        let (data, response) = try await URLSession.shared.data(for: urlReq)
        guard let http = response as? HTTPURLResponse else {
            throw VefSendServiceError.serverError(statusCode: -1, data: data)
        }
        if !(200..<300).contains(http.statusCode) {
            if let str = String(data: data, encoding: .utf8), !str.isEmpty {
                throw VefSendServiceError.apiError(message: str)
            }
            throw VefSendServiceError.serverError(statusCode: http.statusCode, data: data)
        }
        do {
            let decoded = try JSONDecoder().decode(ApiResult.self, from: data)
            return decoded
        } catch {
            throw VefSendServiceError.decodingError
        }
    }
}
