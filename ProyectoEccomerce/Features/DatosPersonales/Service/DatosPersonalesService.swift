import Foundation

// MARK: - DatosPersonalesService
class DatosPersonalesService {
    static let shared = DatosPersonalesService()
    private init() {}
    
    private let baseURL = "http://localhost:8080/api/v1"
    private let baseURLAuth = "http://localhost:8080"
    
    // MARK: - Helper para obtener token
    private func getAuthToken() -> String? {
        return KeychainHelper.shared.read(service: "com.tuapp.auth", account: "accessToken")
    }
    
    // MARK: - Get Usuario ID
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
        
        print("👤 Obteniendo usuario ID...")
        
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
    
        // MARK: - 🆕 Obtener Carrito Completo con Items
    func obtenerCarritoCompleto(carritoId: Int) async throws -> Carrito {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/carrito/detalle/\(carritoId)") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        print("🛒 Obteniendo carrito completo ID=\(carritoId)...")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                if let errorString = String(data: data, encoding: .utf8) {
                    print("❌ Error response: \(errorString)")
                }
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            // ✅ CAMBIO: Usar CarritoDetalleResponse de CarritoModels
            let carritoResponse = try JSONDecoder().decode(CarritoDetalleResponse.self, from: data)
            
            // Calcular subtotal
            let subtotal = carritoResponse.object.carritoItems.reduce(0) { $0 + $1.subtotal }
            print("✅ Carrito obtenido: \(carritoResponse.object.carritoItems.count) items, subtotal: S/ \(subtotal)")
            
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
    
    // MARK: - Get Direcciones Guardadas
    func getDireccionesGuardadas(usuarioId: Int) async throws -> [DireccionGuardada] {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/direcciones/usuario/\(usuarioId)") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        print("📍 Obteniendo direcciones guardadas...")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            let direccionesResponse = try JSONDecoder().decode(DireccionesResponse.self, from: data)
            print("✅ \(direccionesResponse.object.count) direcciones encontradas")
            
            return direccionesResponse.object
            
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
    
    // MARK: - Guardar Dirección
    func guardarDireccion(request: GuardarDireccionRequest) async throws -> DireccionGuardada {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/direccion") else {
            throw APIError.invalidResponse
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            print("❌ Encoding error: \(error)")
            throw APIError.network(error)
        }
        
        print("💾 Guardando dirección...")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: urlRequest)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                if let errorString = String(data: data, encoding: .utf8) {
                    print("❌ Error response: \(errorString)")
                }
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            let direccionResponse = try JSONDecoder().decode(GuardarDireccionResponse.self, from: data)
            print("✅ Dirección guardada correctamente")
            
            return direccionResponse.object
            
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
    
    // MARK: - Crear Venta
    func crearVenta(usuarioId: Int) async throws -> Venta {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/venta") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let ventaRequest = CrearVentaRequest(usuarioId: usuarioId, estado: "PENDIENTE")
        
        do {
            request.httpBody = try JSONEncoder().encode(ventaRequest)
        } catch {
            print("❌ Encoding error: \(error)")
            throw APIError.network(error)
        }
        
        print("🛒 Creando venta...")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            let ventaResponse = try JSONDecoder().decode(CrearVentaResponse.self, from: data)
            print("✅ Venta creada: ID=\(ventaResponse.object.id)")
            
            return ventaResponse.object
            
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
    
    // MARK: - Get Segunda Venta Pendiente
    func getSegundaVentaPendiente(usuarioId: Int) async throws -> Int? {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/venta/segunda-pendiente/\(usuarioId)") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        print("🔍 Buscando segunda venta pendiente...")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            let ventaResponse = try JSONDecoder().decode(SegundaVentaPendienteResponse.self, from: data)
            
            if let ventaId = ventaResponse.object {
                print("✅ Segunda venta pendiente encontrada: ID=\(ventaId)")
            } else {
                print("✅ No hay segunda venta pendiente")
            }
            
            return ventaResponse.object
            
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
    
    // MARK: - Eliminar Venta
    func eliminarVenta(ventaId: Int) async throws {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/venta/\(ventaId)") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        print("🗑️ Eliminando venta ID=\(ventaId)...")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            print("✅ Venta eliminada correctamente")
            
        } catch let error as APIError {
            throw error
        } catch {
            print("❌ Network error: \(error)")
            throw APIError.network(error)
        }
    }
    
           // MARK: - Pasar Carrito a Venta Detalle
    func pasarCarritoAVentaDetalle(ventaId: Int, carritoId: Int) async throws {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        // ✅ CAMBIO: Usar el endpoint correcto
        guard let url = URL(string: "\(baseURL)/carritodetalle") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let carritoDetalleRequest = CarritoDetalleRequest(ventaId: ventaId, carritoId: carritoId)
        
        do {
            request.httpBody = try JSONEncoder().encode(carritoDetalleRequest)
            
            if let jsonString = String(data: request.httpBody!, encoding: .utf8) {
                print("📤 Request Body: \(jsonString)")
            }
            print("📤 URL: \(url.absoluteString)")
            
        } catch {
            print("❌ Encoding error: \(error)")
            throw APIError.network(error)
        }
        
        print("📦 Pasando carrito a venta detalle...")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            print("📥 Status Code: \(httpResponse.statusCode)")
            if let responseString = String(data: data, encoding: .utf8) {
                print("📥 Response Body: \(responseString)")
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                if let errorString = String(data: data, encoding: .utf8) {
                    print("❌ Error response: \(errorString)")
                }
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            print("✅ Carrito pasado a venta detalle correctamente")
            
        } catch let error as APIError {
            throw error
        } catch {
            print("❌ Network error: \(error)")
            throw APIError.network(error)
        }
    }
    // MARK: - Guardar Datos Personales
    func guardarDatosPersonales(request: DatosPersonalesRequest) async throws -> DatosPersonales {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/dato-personal") else {
            throw APIError.invalidResponse
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
            
            if let jsonString = String(data: urlRequest.httpBody!, encoding: .utf8) {
                print("📤 JSON enviado: \(jsonString)")
            }
        } catch {
            print("❌ Encoding error: \(error)")
            throw APIError.network(error)
        }
        
        print("💾 Guardando datos personales...")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: urlRequest)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                if let errorString = String(data: data, encoding: .utf8) {
                    print("❌ Error response: \(errorString)")
                }
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            let datosResponse = try JSONDecoder().decode(DatosPersonalesResponse.self, from: data)
            print("✅ Datos personales guardados: ID=\(datosResponse.object.id)")
            
            return datosResponse.object
            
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
    
    // MARK: - Crear Envío
    func crearEnvio(request: EnvioRequest) async throws -> Envio {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/envio") else {
            throw APIError.invalidResponse
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            print("❌ Encoding error: \(error)")
            throw APIError.network(error)
        }
        
        print("📦 Creando envío...")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: urlRequest)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                if let errorString = String(data: data, encoding: .utf8) {
                    print("❌ Error response: \(errorString)")
                }
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            let envioResponse = try JSONDecoder().decode(EnvioResponse.self, from: data)
            print("✅ Envío creado: ID=\(envioResponse.object.id)")
            
            return envioResponse.object
            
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
    
    // MARK: - Registrar Pago
    func registrarPago(request: PagoRequest) async throws -> Pago {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/pago") else {
            throw APIError.invalidResponse
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            print("❌ Encoding error: \(error)")
            throw APIError.network(error)
        }
        
        print("💳 Registrando pago...")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: urlRequest)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                if let errorString = String(data: data, encoding: .utf8) {
                    print("❌ Error response: \(errorString)")
                }
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            let pagoResponse = try JSONDecoder().decode(PagoResponse.self, from: data)
            print("✅ Pago registrado: ID=\(pagoResponse.object.id)")
            
            return pagoResponse.object
            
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
    
    // MARK: - Actualizar Venta
    func actualizarVenta(request: ActualizarVentaRequest) async throws -> Venta {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/venta/\(request.id)") else {
            throw APIError.invalidResponse
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "PUT"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            print("❌ Encoding error: \(error)")
            throw APIError.network(error)
        }
        
        print("🔄 Actualizando venta ID=\(request.id)...")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: urlRequest)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                if let errorString = String(data: data, encoding: .utf8) {
                    print("❌ Error response: \(errorString)")
                }
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            let ventaResponse = try JSONDecoder().decode(ActualizarVentaResponse.self, from: data)
            print("✅ Venta actualizada correctamente")
            
            return ventaResponse.object
            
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
    
    // MARK: - Actualizar Carrito
    func actualizarCarrito(carritoId: Int, request: ActualizarCarritoRequest) async throws {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/carrito/\(carritoId)") else {
            throw APIError.invalidResponse
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "PUT"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            print("❌ Encoding error: \(error)")
            throw APIError.network(error)
        }
        
        print("🔄 Actualizando carrito ID=\(carritoId)...")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: urlRequest)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                if let errorString = String(data: data, encoding: .utf8) {
                    print("❌ Error response: \(errorString)")
                }
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            print("✅ Carrito actualizado correctamente")
            
        } catch let error as APIError {
            throw error
        } catch {
            print("❌ Network error: \(error)")
            throw APIError.network(error)
        }
    }
    
    // MARK: - Enviar Correo con Detalles
    func enviarCorreoConDetalles(envioId: Int) async throws {
        guard let token = getAuthToken() else {
            throw APIError.status(401, Data())
        }
        
        guard let url = URL(string: "\(baseURL)/registrar?id=\(envioId)") else {
            throw APIError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        print("📧 Enviando correo con detalles...")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.status(httpResponse.statusCode, data)
            }
            
            print("✅ Correo enviado correctamente")
            
        } catch let error as APIError {
            throw error
        } catch {
            print("❌ Network error: \(error)")
            throw APIError.network(error)
        }
    }
    
        // MARK: - Proceso Completo: Crear Venta desde Carrito
    func crearVentaDesdeCarrito(carritoId: Int) async throws -> Int {
        print("🔐 Token: \(getAuthToken()?.prefix(20) ?? "NO TOKEN")...")
        
        // 1. Obtener usuario ID
        print("📍 Paso 1/4: Obteniendo usuario ID...")
        let usuarioId = try await getUsuarioId()
        print("✅ Usuario ID obtenido: \(usuarioId)")
        
        // 2. Crear venta
        print("📍 Paso 2/4: Creando venta...")
        let venta = try await crearVenta(usuarioId: usuarioId)
        print("✅ Venta creada: ID=\(venta.id)")
        
        // 3. Verificar si hay otra venta pendiente
        print("📍 Paso 3/4: Verificando segunda venta pendiente...")
        if let otraVentaPendienteId = try await getSegundaVentaPendiente(usuarioId: usuarioId),
           otraVentaPendienteId != venta.id {
            print("⚠️ Segunda venta pendiente encontrada: \(otraVentaPendienteId), eliminando...")
            try await eliminarVenta(ventaId: otraVentaPendienteId)
            print("✅ Segunda venta eliminada")
        } else {
            print("✅ No hay segunda venta pendiente")
        }
        
        // 4. Pasar carrito a venta detalle
        print("📍 Paso 4/4: Pasando carrito a venta detalle...")
        try await pasarCarritoAVentaDetalle(ventaId: venta.id, carritoId: carritoId)
        print("✅ Carrito pasado a venta detalle")
        
        print("🎉 Proceso completo: Venta ID=\(venta.id)")
        
        return venta.id
    }
}