import Foundation

// MARK: - CarritoService
class CarritoService {
    static let shared = CarritoService()
    private init() {}
    
    private let baseURL = "http://localhost:8080/api/v1"
    private let baseURLAuth = "http://localhost:8080"
    
    // MARK: - Helper para obtener token
    private func getAuthToken() -> String? {
        return KeychainHelper.shared.read(service: "com.tuapp.auth", account: "accessToken")
    }
    
    // MARK: - Get Usuario ID
    /// Obtiene el ID del usuario autenticado
    /// - Returns: ID del usuario
    func getUsuarioId() async throws -> Int {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURLAuth)/usuario-id") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        print("👤 Fetching usuario ID...")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            let usuarioId = try JSONDecoder().decode(Int.self, from: data)
            print("✅ Usuario ID: \(usuarioId)")
            
            return usuarioId
            
        } catch let error as APIError {
            throw error
        } catch {
            print("❌ Network error: \(error)")
            throw APIError.network(error)
        }
    }
    
    // MARK: - Get Carrito Abierto
    /// Obtiene el carrito abierto del usuario
    /// - Parameter usuarioId: ID del usuario
    /// - Returns: Carrito abierto o nil si no existe
    func getCarritoAbierto(usuarioId: Int) async throws -> Carrito? {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/carrito/abierto/usuario/\(usuarioId)") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        print("🛒 Buscando carrito abierto para usuario: \(usuarioId)")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            let carritoResponse = try JSONDecoder().decode(CarritoAbiertoResponse.self, from: data)
            
            if let carrito = carritoResponse.object?.first {
                print("✅ Carrito abierto encontrado: ID=\(carrito.id)")
                return carrito
            } else {
                print("ℹ️ No hay carrito abierto")
                return nil
            }
            
        } catch let error as APIError {
            throw error
        } catch let decodingError as DecodingError {
            print("❌ Decoding error: \(decodingError)")
            throw APIError.decoding(decodingError)
        } catch {
            print("❌ Network error: \(error)")
            throw APIError.network(error)
        }
    }
    
    // MARK: - ✅ Get Carrito Detalle (NUEVO)
    /// Obtiene el detalle completo del carrito con sus items
    /// - Parameter carritoId: ID del carrito
    /// - Returns: Carrito con items detallados
    func getCarritoDetalle(carritoId: Int) async throws -> Carrito {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/carrito/\(carritoId)") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        print("📦 Obteniendo carrito detalle: \(carritoId)")
        
                // En la función getCarritoDetalle, después de obtener los datos:
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            // ✅ AGREGAR ESTO PARA VER EL JSON RAW
            if let jsonString = String(data: data, encoding: .utf8) {
                print("📝 JSON RAW del carrito:")
                print(jsonString)
            }
            
            let carritoResponse = try JSONDecoder().decode(CarritoDetalleResponse.self, from: data)
            print("✅ Carrito detalle obtenido: \(carritoResponse.object.carritoItems.count) items")
            
            return carritoResponse.object
            
        } catch let decodingError as DecodingError {
            print("❌ Decoding error: \(decodingError)")
            throw APIError.decoding(decodingError)
        }
    }
    
    // MARK: - Create Carrito
    /// Crea un nuevo carrito para el usuario
    /// - Parameter usuarioId: ID del usuario
    /// - Returns: Carrito creado
    func crearCarrito(usuarioId: Int) async throws -> Carrito {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/carrito") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let requestBody = CrearCarritoRequest(usuarioId: usuarioId, estado: "ABIERTO")
        
        do {
            request.httpBody = try JSONEncoder().encode(requestBody)
        } catch {
            print("❌ Encoding error: \(error)")
            throw APIError.network(error)
        }
        
        print("🆕 Creando nuevo carrito para usuario: \(usuarioId)")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            let carritoResponse = try JSONDecoder().decode(CrearCarritoResponse.self, from: data)
            print("✅ Carrito creado: ID=\(carritoResponse.object.id)")
            
            return carritoResponse.object
            
        } catch let error as APIError {
            throw error
        } catch let decodingError as DecodingError {
            print("❌ Decoding error: \(decodingError)")
            throw APIError.decoding(decodingError)
        } catch {
            print("❌ Network error: \(error)")
            throw APIError.network(error)
        }
    }
    
    // MARK: - Add Item to Cart
    /// Agrega un item al carrito (o incrementa cantidad si ya existe)
    /// - Parameters:
    ///   - carritoId: ID del carrito
    ///   - prendaId: ID de la prenda
    ///   - tallaId: ID de la talla
    /// - Returns: true si se incrementó, false si no existía
    func agregarItem(carritoId: Int, prendaId: Int, tallaId: Int) async throws -> Bool {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        var components = URLComponents(string: "\(baseURL)/carrito-item/agregar")
        components?.queryItems = [
            URLQueryItem(name: "carritoId", value: String(carritoId)),
            URLQueryItem(name: "prendaId", value: String(prendaId)),
            URLQueryItem(name: "tallaId", value: String(tallaId))
        ]
        
        guard let url = components?.url else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        print("➕ Intentando agregar/incrementar item: prenda=\(prendaId), talla=\(tallaId)")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            if (200...299).contains(httpResponse.statusCode) {
                print("✅ Item incrementado")
                return true
            } else {
                print("ℹ️ Item no existe, se debe crear")
                return false
            }
            
        } catch let error as APIError {
            throw error
        } catch {
            print("❌ Network error: \(error)")
            throw APIError.network(error)
        }
    }
    
    // MARK: - Create Cart Item
    /// Crea un nuevo item en el carrito
    /// - Parameters:
    ///   - carritoId: ID del carrito
    ///   - prendaId: ID de la prenda
    ///   - talla: Nombre de la talla
    ///   - precioUnitario: Precio unitario
    func crearCarritoItem(carritoId: Int, prendaId: Int, talla: String, precioUnitario: Double) async throws {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/carrito-item") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let requestBody = CrearCarritoItemRequest(
            carritoId: carritoId,
            prendaId: prendaId,
            talla: talla,
            cantidad: 1,
            precioUnitario: precioUnitario
        )
        
        do {
            request.httpBody = try JSONEncoder().encode(requestBody)
        } catch {
            print("❌ Encoding error: \(error)")
            throw APIError.network(error)
        }
        
        print("🆕 Creando item en carrito: \(talla) - S/ \(precioUnitario)")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            print("✅ Item creado en carrito")
            
        } catch let error as APIError {
            throw error
        } catch {
            print("❌ Network error: \(error)")
            throw APIError.network(error)
        }
    }
    
    // MARK: - ✅ Actualizar Cantidad Item (NUEVO)
    /// Actualiza la cantidad de un item del carrito
    /// - Parameters:
    ///   - itemId: ID del item
    ///   - cantidad: Nueva cantidad
    func actualizarCantidadItem(itemId: Int, cantidad: Int) async throws {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/carrito-item/\(itemId)/cantidad?cantidad=\(cantidad)") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        print("🔄 Actualizando cantidad item \(itemId): \(cantidad)")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            print("✅ Cantidad actualizada")
            
        } catch let error as APIError {
            throw error
        } catch {
            print("❌ Network error: \(error)")
            throw APIError.network(error)
        }
    }
    
    // MARK: - ✅ Restar Stock (NUEVO)
    /// Resta stock de una prenda/talla
    /// - Parameters:
    ///   - prendaId: ID de la prenda
    ///   - tallaId: ID de la talla
    ///   - cantidad: Cantidad a restar
    func restarStock(prendaId: Int, tallaId: Int, cantidad: Int = 1) async throws {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/restar-uno?prendaId=\(prendaId)&tallaId=\(tallaId)") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        print("📉 Restando stock: prenda=\(prendaId), talla=\(tallaId)")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            print("✅ Stock restado")
            
        } catch let error as APIError {
            throw error
        } catch {
            print("❌ Network error: \(error)")
            throw APIError.network(error)
        }
    }
    
    // MARK: - ✅ Sumar Stock (NUEVO)
    /// Suma stock de una prenda/talla
    /// - Parameters:
    ///   - prendaId: ID de la prenda
    ///   - tallaId: ID de la talla
    ///   - cantidad: Cantidad a sumar
    func sumarStock(prendaId: Int, tallaId: Int, cantidad: Int) async throws {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/sumar-uno?prendaId=\(prendaId)&tallaId=\(tallaId)") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        print("📈 Sumando stock: prenda=\(prendaId), talla=\(tallaId)")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            print("✅ Stock sumado")
            
        } catch let error as APIError {
            throw error
        } catch {
            print("❌ Network error: \(error)")
            throw APIError.network(error)
        }
    }
    
    // MARK: - ✅ Eliminar Carrito Item (NUEVO)
    /// Elimina un item del carrito
    /// - Parameter itemId: ID del item a eliminar
    func eliminarCarritoItem(itemId: Int) async throws {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/carrito-item/\(itemId)") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        print("🗑️ Eliminando item: \(itemId)")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            print("✅ Item eliminado")
            
        } catch let error as APIError {
            throw error
        } catch {
            print("❌ Network error: \(error)")
            throw APIError.network(error)
        }
    }
    
    // MARK: - ✅ Aplicar Cupón (NUEVO)
    /// Aplica un cupón de descuento
    /// - Parameters:
    ///   - usuarioId: ID del usuario
    ///   - codigoCupon: Código del cupón
    /// - Returns: Descuento aplicado
    func aplicarCupon(usuarioId: Int, codigoCupon: String) async throws -> Descuento {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/aplicar") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let requestBody: [String: Any] = [
            "usuarioId": usuarioId,
            "codigo": codigoCupon
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        } catch {
            print("❌ Encoding error: \(error)")
            throw APIError.network(error)
        }
        
        print("🎟️ Aplicando cupón: \(codigoCupon)")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            let cuponResponse = try JSONDecoder().decode(AplicarCuponResponse.self, from: data)
            print("✅ Cupón aplicado: \(cuponResponse.object.porcentaje)%")
            
            return cuponResponse.object
            
        } catch let error as APIError {
            throw error
        } catch let decodingError as DecodingError {
            print("❌ Decoding error: \(decodingError)")
            throw APIError.decoding(decodingError)
        } catch {
            print("❌ Network error: \(error)")
            throw APIError.network(error)
        }
    }
    
    // MARK: - Get Cart Item Count
    /// Obtiene la cantidad total de items en el carrito
    /// - Parameter carritoId: ID del carrito
    /// - Returns: Cantidad de items
    func getCantidadItems(carritoId: Int) async throws -> Int {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/carrito/\(carritoId)/cantidad-items") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            let cantidadResponse = try JSONDecoder().decode(CantidadItemsResponse.self, from: data)
            print("🔢 Cantidad items en carrito: \(cantidadResponse.object)")
            
            return cantidadResponse.object
            
        } catch let error as APIError {
            throw error
        } catch let decodingError as DecodingError {
            print("❌ Decoding error: \(decodingError)")
            throw APIError.decoding(decodingError)
        } catch {
            print("❌ Network error: \(error)")
            throw APIError.network(error)
        }
    }
}