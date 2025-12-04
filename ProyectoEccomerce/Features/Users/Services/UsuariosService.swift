import Foundation

final class UsuariosService {
    private let client: APIClient
    init(client: APIClient = DefaultAPIClient()) { self.client = client }

    func fetch(page: Int = 1, size: Int = 10) async throws -> UsuariosPage {
        let ep = Endpoint(
            path: "/api/v1/usuarios",
            method: .GET,
            query: [
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "size", value: String(size))
            ]
        )
        let res: UsuariosResponse = try await client.send(ep, decoder: .apiWithFractionalISO8601)
        return res.object
    }
}

