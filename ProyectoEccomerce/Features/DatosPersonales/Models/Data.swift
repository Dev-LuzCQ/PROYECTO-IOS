import Foundation

// MARK: - Dirección Guardada
struct DireccionGuardada: Codable, Identifiable {
    let id: Int
    let nombres: String
    let apellidos: String
    let dni: String
    let departamento: String
    let provincia: String
    let distrito: String
    let calle: String
    let detalle: String
    let telefono: String
    let usuarioId: Int
}

struct DireccionesResponse: Codable {
    let mensaje: String
    let object: [DireccionGuardada]
}

// MARK: - Guardar Dirección
struct GuardarDireccionRequest: Codable {
    let usuarioId: Int
    let nombres: String
    let apellidos: String
    let dni: String
    let telefono: String
    let departamento: String
    let provincia: String
    let distrito: String
    let calle: String
    let detalle: String
}

struct GuardarDireccionResponse: Codable {
    let mensaje: String
    let object: DireccionGuardada
}

// MARK: - Venta
struct Venta: Codable, Identifiable {
    let id: Int
    let usuarioId: Int
    let estado: String
    let fechaVenta: String?
    let total: Double?
}

struct CrearVentaRequest: Codable {
    let usuarioId: Int
    let estado: String
}

struct CrearVentaResponse: Codable {
    let mensaje: String
    let object: Venta
}

struct SegundaVentaPendienteResponse: Codable {
    let mensaje: String
    let object: Int?
}

// MARK: - Carrito Detalle Request (para pasar a venta)
struct CarritoDetalleRequest: Codable {
    let ventaId: Int
    let carritoId: Int
}

struct CarritoDetalleResponses: Codable {
    let mensaje: String
}

// MARK: - Datos Personales (para checkout)
struct DatosPersonales: Codable, Identifiable {
    let id: Int
    let nombres: String
    let apellidos: String
    let dni: String
    let telefono: String
    let email: String
    let departamento: String
    let provincia: String
    let distrito: String
    let calle: String
    let detalle: String
    let usuarioId: Int
}

struct DatosPersonalesRequest: Codable {
    let nombres: String
    let apellidos: String
    let usuarioId: Int
    let dni: String
    let departamento: String
    let provincia: String
    let distrito: String
    let calle: String
    let detalle: String
    let telefono: String
    let email: String
}

struct DatosPersonalesResponse: Codable {
    let mensaje: String
    let object: DatosPersonales
}

// MARK: - Envío
struct Envio: Codable, Identifiable {
    let id: Int
    let venta: VentaDetallada?        // ✅ Cambio: objeto venta completo
    let datosPersonales: DatosPersonales
    let costoEnvio: Double
    let fechaEnvio: String
    let fechaEntrega: String
    let estado: String
    let metodoEnvio: String
    let trackingNumber: String
    let createdAt: String?
    let updatedAt: String?
}

// MARK: - Venta Detallada (para Envio)
struct VentaDetallada: Codable {
    let id: Int
    let usuarioId: Int
    let fechaCreacion: String
    let estado: String
    let updatedAt: String?
    let detalles: [VentaDetalle]?
}

// MARK: - Venta Detalle (items de la venta)
struct VentaDetalle: Codable {
    let id: Int
    let cantidad: Int
    let precioUnitario: Double
}

struct EnvioRequest: Codable {
    let ventaId: Int
    let datosPersonalesId: Int
    let costoEnvio: Double
    let fechaEnvio: String
    let fechaEntrega: String
    let estado: String
    let metodoEnvio: String
    let trackingNumber: String
}

struct EnvioResponse: Codable {
    let mensaje: String
    let object: Envio
}

// MARK: - Pago
struct Pago: Codable, Identifiable {
    let id: Int
    let venta: VentaDetallada?        // ✅ objeto venta completo
    let monto: Double
    let metodoPago: MetodoPago?       // ✅ objeto metodoPago completo (no metodoId)
    let estado: String
    let fechaCreacion: String?        // ✅ fechaCreacion (no fechaPago)
    let updatedAt: String?
}

// MARK: - Método de Pago
struct MetodoPago: Codable, Identifiable {
    let id: Int
    let tipoPago: String
}

struct PagoRequest: Codable {
    let ventaId: Int
    let monto: Double
    let metodoId: Int
    let estado: String
}

struct PagoResponse: Codable {
    let mensaje: String
    let object: Pago
}

// MARK: - Actualizar Venta
struct ActualizarVentaRequest: Codable {
    let id: Int
    let usuarioId: Int
    let estado: String
}

struct ActualizarVentaResponse: Codable {
    let mensaje: String
    let object: Venta
}

// MARK: - Actualizar Carrito
struct ActualizarCarritoRequest: Codable {
    let usuarioId: Int
    let estado: String
}

struct ActualizarCarritoResponse: Codable {
    let mensaje: String
}