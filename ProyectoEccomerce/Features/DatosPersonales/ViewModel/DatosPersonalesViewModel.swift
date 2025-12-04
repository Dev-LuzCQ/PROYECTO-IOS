import Foundation
import SwiftUI
import Combine

@MainActor
class DatosPersonalesViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var datos = DatosPersonalesModel()
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var ventaId: Int?
    @Published var envioId: Int?
    @Published var pagoExitoso = false
    @Published var subtotal: Double = 0.0
    
    // MARK: - Validation States
    @Published var mostrarErrorCorreo = false
    @Published var mostrarErrorNombre = false
    @Published var mostrarErrorApellidos = false
    @Published var mostrarErrorDocumento = false
    @Published var mostrarErrorTelefono = false
    @Published var mostrarErrorAcepta = false
    
    private let service = DatosPersonalesService.shared
    
    // MARK: - Computed Properties
    
    var formularioValido: Bool {
        datos.acepta
    }
    
    var camposCompletados: Int {
        var count = 0
        if !datos.correo.isEmpty { count += 1 }
        if !datos.nombre.isEmpty { count += 1 }
        if !datos.apellidos.isEmpty { count += 1 }
        if !datos.documento.isEmpty { count += 1 }
        if !datos.telefono.isEmpty { count += 1 }
        return count
    }
    
    // MARK: - Lifecycle
    
    func cargarDatosGuardados() async {
        isLoading = true
        
        do {
            let usuarioId = try await service.getUsuarioId()
            let direcciones = try await service.getDireccionesGuardadas(usuarioId: usuarioId)
            
            if let direccion = direcciones.first {
                datos.nombre = direccion.nombres
                datos.apellidos = direccion.apellidos
                datos.documento = direccion.dni
                datos.telefono = direccion.telefono
                datos.departamento = direccion.departamento
                datos.provincia = direccion.provincia
                datos.distrito = direccion.distrito
                datos.calle = direccion.calle
                datos.detalle = direccion.detalle
                
                print("✅ Datos guardados cargados")
            }
            
        } catch {
            print("⚠️ No se pudieron cargar datos guardados: \(error)")
        }
        
        isLoading = false
    }
    
    // MARK: - Field Updates
    
    func actualizarCorreo(_ nuevoCorreo: String) {
        let limitado = ValidacionDatos.limitarTexto(nuevoCorreo, maximo: 100)
        datos.correo = limitado
        mostrarErrorCorreo = false
    }
    
    func actualizarNombre(_ nuevoNombre: String) {
        let limitado = ValidacionDatos.limitarTexto(nuevoNombre, maximo: 50)
        datos.nombre = limitado
        mostrarErrorNombre = false
    }
    
    func actualizarApellidos(_ nuevosApellidos: String) {
        let limitado = ValidacionDatos.limitarTexto(nuevosApellidos, maximo: 50)
        datos.apellidos = limitado
        mostrarErrorApellidos = false
    }
    
    func actualizarDocumento(_ nuevoDocumento: String) {
        let soloNumeros = nuevoDocumento.filter { $0.isNumber }
        datos.documento = String(soloNumeros.prefix(8))
        mostrarErrorDocumento = false
    }
    
    func actualizarTelefono(_ nuevoTelefono: String) {
        let soloNumeros = nuevoTelefono.filter { $0.isNumber }
        let limitado = String(soloNumeros.prefix(9))
        datos.telefono = ValidacionDatos.formatearTelefono(limitado)
        mostrarErrorTelefono = false
    }
    
    func toggleCheckbox(_ campo: WritableKeyPath<DatosPersonalesModel, Bool>) {
        datos[keyPath: campo].toggle()
        
        if campo == \DatosPersonalesModel.acepta {
            mostrarErrorAcepta = false
        }
    }
    
    // MARK: - Validation
    
    private func validarCampos() -> Bool {
        var esValido = true
        
        if !datos.acepta {
            mostrarErrorAcepta = true
            esValido = false
        }
        
        if !datos.correo.isEmpty && !datos.esCorreoValido {
            mostrarErrorCorreo = true
            esValido = false
        }
        
        if !datos.documento.isEmpty && !datos.esDocumentoValido {
            mostrarErrorDocumento = true
            esValido = false
        }
        
        if !datos.telefono.isEmpty && !datos.esTelefonoValido {
            mostrarErrorTelefono = true
            esValido = false
        }
        
        return esValido
    }
    
    // MARK: - Submit
    
    func procesarFormulario(carritoId: Int) async -> Bool {
        guard validarCampos() else {
            errorMessage = "Por favor, acepta los términos y condiciones"
            return false
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let ventaIdCreado = try await service.crearVentaDesdeCarrito(carritoId: carritoId)
            self.ventaId = ventaIdCreado
            
            print("✅ Venta creada exitosamente: ID=\(ventaIdCreado)")
            isLoading = false
            return true
            
        } catch {
            print("❌ Error al procesar formulario: \(error)")
            errorMessage = "Ocurrió un error al procesar la venta. Intenta nuevamente."
            isLoading = false
            return false
        }
    }
    
    // MARK: - Guardar Dirección
    func guardarDireccionSiCorresponde() async throws {
        guard datos.guardarData1 else {
            print("⏭️ Usuario no desea guardar dirección")
            return
        }
        
        guard !datos.nombre.isEmpty,
              !datos.apellidos.isEmpty,
              !datos.documento.isEmpty,
              !datos.telefono.isEmpty else {
            print("⚠️ Faltan datos para guardar dirección")
            return
        }
        
        let usuarioId = try await service.getUsuarioId()
        
        let request = GuardarDireccionRequest(
            usuarioId: usuarioId,
            nombres: datos.nombre,
            apellidos: datos.apellidos,
            dni: datos.documento,
            telefono: datos.telefono.replacingOccurrences(of: " ", with: ""),
            departamento: datos.departamento,
            provincia: datos.provincia,
            distrito: datos.distrito,
            calle: datos.calle,
            detalle: datos.detalle
        )
        
        _ = try await service.guardarDireccion(request: request)
        print("✅ Dirección guardada exitosamente")
    }
    
    // MARK: - 🆕 PROCESO COMPLETO DE PAGO
    func procesarPagoCompleto(carritoId: Int, montoTotal: Double, metodoId: Int) async throws {
        guard let ventaId = ventaId else {
            print("❌ Error: ventaId es nil")
            throw NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "No hay venta creada"])
        }
        
        print("💳 Iniciando proceso de pago completo...")
        print("   - Venta ID: \(ventaId)")
        print("   - Carrito ID: \(carritoId)")
        print("   - Monto: S/ \(montoTotal)")
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            // 1. Guardar datos personales
            print("📍 1/5: Guardando datos personales...")
            let datosGuardados = try await guardarDatosPersonales()
            print("✅ Datos guardados: ID=\(datosGuardados.id)")
            
            // 2. Crear envío
            print("📍 2/5: Creando envío...")
            let envio = try await crearEnvio(ventaId: ventaId, datosPersonalesId: datosGuardados.id)
            self.envioId = envio.id
            print("✅ Envío creado: ID=\(envio.id)")
            
            // 3. Registrar pago
            print("📍 3/5: Registrando pago...")
            let pago = try await registrarPago(ventaId: ventaId, monto: montoTotal, metodoId: metodoId)
            print("✅ Pago registrado: ID=\(pago.id)")
            
            // 4. Actualizar venta a COMPLETADO
            print("📍 4/5: Actualizando venta...")
            let usuarioId = try await DatosPersonalesService.shared.getUsuarioId()
            try await actualizarVenta(ventaId: ventaId, usuarioId: usuarioId, estado: "COMPLETADO")
            print("✅ Venta actualizada")
            
            // 5. Actualizar carrito a CERRADO
            print("📍 5/5: Actualizando carrito...")
            try await actualizarCarrito(carritoId: carritoId, usuarioId: usuarioId, estado: "CERRADO")
            print("✅ Carrito cerrado")
            
            // 6. Enviar correo
            print("📧 Enviando correo con detalles...")
            try await enviarCorreo(envioId: envio.id)
            print("✅ Correo enviado")
            
            pagoExitoso = true
            print("🎉 ¡PAGO COMPLETADO EXITOSAMENTE!")
            
        } catch {
            print("❌ ERROR EN PAGO COMPLETO: \(error)")
            errorMessage = "Error al procesar el pago: \(error.localizedDescription)"
            throw error
        }
    }
    
    // MARK: - Métodos privados del flujo de pago
    
    private func guardarDatosPersonales() async throws -> DatosPersonales {
        let usuarioId = try await service.getUsuarioId()
        
        let request = DatosPersonalesRequest(
            nombres: datos.nombre,
            apellidos: datos.apellidos,
            usuarioId: usuarioId,
            dni: datos.documento,
            departamento: datos.departamento,
            provincia: datos.provincia,
            distrito: datos.distrito,
            calle: datos.calle,
            detalle: datos.detalle,
            telefono: datos.telefono.replacingOccurrences(of: " ", with: ""),
            email: datos.correo
        )
        
        return try await service.guardarDatosPersonales(request: request)
    }
    
    private func crearEnvio(ventaId: Int, datosPersonalesId: Int) async throws -> Envio {
        let fechaActual = Date()
        let fechaEntrega = Calendar.current.date(byAdding: .day, value: 3, to: fechaActual)!
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        let request = EnvioRequest(
            ventaId: ventaId,
            datosPersonalesId: datosPersonalesId,
            costoEnvio: 10.0,
            fechaEnvio: dateFormatter.string(from: fechaActual),
            fechaEntrega: dateFormatter.string(from: fechaEntrega),
            estado: "EN_PREPARACION",
            metodoEnvio: "DELIVERY",
            trackingNumber: "TRK\(Int.random(in: 100000...999999))"
        )
        
        return try await service.crearEnvio(request: request)
    }
    
    private func registrarPago(ventaId: Int, monto: Double, metodoId: Int) async throws -> Pago {
        let request = PagoRequest(
            ventaId: ventaId,
            monto: monto,
            metodoId: metodoId,
            estado: "COMPLETADO"
        )
        
        return try await service.registrarPago(request: request)
    }
    
    private func actualizarVenta(ventaId: Int, usuarioId: Int, estado: String) async throws {
        let request = ActualizarVentaRequest(
            id: ventaId,
            usuarioId: usuarioId,
            estado: estado
        )
        
        _ = try await service.actualizarVenta(request: request)
    }
    
    private func actualizarCarrito(carritoId: Int, usuarioId: Int, estado: String) async throws {
        let request = ActualizarCarritoRequest(
            usuarioId: usuarioId,
            estado: estado
        )
        
        try await service.actualizarCarrito(carritoId: carritoId, request: request)
    }
    
    private func enviarCorreo(envioId: Int) async throws {
        try await service.enviarCorreoConDetalles(envioId: envioId)
    }
    
    // MARK: - Reset
    
    func resetearFormulario() {
        datos = DatosPersonalesModel()
        errorMessage = nil
        ventaId = nil
        envioId = nil
        pagoExitoso = false
        limpiarErrores()
    }
    
    private func limpiarErrores() {
        mostrarErrorCorreo = false
        mostrarErrorNombre = false
        mostrarErrorApellidos = false
        mostrarErrorDocumento = false
        mostrarErrorTelefono = false
        mostrarErrorAcepta = false
    }
    
    // MARK: - Helpers
    
    var progresoFormulario: String {
        let totalCampos = 5
        let porcentaje = (Double(camposCompletados) / Double(totalCampos)) * 100
        return String(format: "%.0f%%", porcentaje)
    }
}