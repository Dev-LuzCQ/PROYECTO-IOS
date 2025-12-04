import Foundation

// MARK: - Carrito Models

// Response para obtener carrito abierto
struct CarritoAbiertoResponse: Codable {
    let mensaje: String
    let object: [Carrito]? // Array de carritos
}

// Modelo de Carrito
struct Carrito: Codable, Identifiable {
    let id: Int
    let usuarioId: Int?
    let fechaCreacion: String?
    let estado: String
    var carritoItems: [CarritoItemDetail]
    
    // ✅ AGREGADO: Inicializador con valores por defecto
    init(id: Int, usuarioId: Int?, fechaCreacion: String?, estado: String, carritoItems: [CarritoItemDetail] = []) {
        self.id = id
        self.usuarioId = usuarioId
        self.fechaCreacion = fechaCreacion
        self.estado = estado
        self.carritoItems = carritoItems
    }
    
    // ✅ AGREGADO: init(from decoder:) para manejar carritoItems opcional
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        usuarioId = try container.decodeIfPresent(Int.self, forKey: .usuarioId)
        fechaCreacion = try container.decodeIfPresent(String.self, forKey: .fechaCreacion)
        estado = try container.decode(String.self, forKey: .estado)
        
        // Si carritoItems no viene en el JSON, usar array vacío
        carritoItems = (try? container.decode([CarritoItemDetail].self, forKey: .carritoItems)) ?? []
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case usuarioId
        case fechaCreacion
        case estado
        case carritoItems
    }
}

// Response para carrito con detalle
struct CarritoDetalleResponse: Codable {
    let mensaje: String
    let object: Carrito
}

// Request para crear carrito
struct CrearCarritoRequest: Codable {
    let usuarioId: Int
    let estado: String
}

// Response para crear carrito
struct CrearCarritoResponse: Codable {
    let mensaje: String
    let object: Carrito
}

// MARK: - CarritoItem Models

// Modelo de item del carrito (simple)
struct CarritoItem: Codable, Identifiable {
    let id: Int
    let carritoId: Int
    let prendaId: Int
    let talla: String
    let cantidad: Int
    let precioUnitario: Double
    let createdAt: String?
    let updatedAt: String?
    
    var subtotal: Double {
        Double(cantidad) * precioUnitario
    }
}

// Modelo de item con detalle completo
struct CarritoItemDetail: Codable, Identifiable {
    let id: Int
    var cantidad: Int
    let precioUnitario: Double
    let prenda: PrendaCarrito
    let talla: TallaCarrito
    
    var subtotal: Double {
        Double(cantidad) * precioUnitario
    }
}

// MARK: - Imagen Prenda
struct ImagenPrendaCarrito: Codable, Identifiable {
    let id: Int
    let principal: String
    let hover: String
    let img1: String
    let img2: String
    let video: String?
}

// MARK: - Prenda para carrito
struct PrendaCarrito: Codable, Identifiable {
    let id: Int
    let nombre: String
    let descripcion: String
    let precio: Double
    let activo: Bool
    let createdAt: String
    let updatedAt: String
    let imagen: ImagenPrendaCarrito
    let marca: MarcaCarrito
    let categoria: CategoriaCarrito
    let proveedor: ProveedorCarrito
    let genero: GeneroCarrito
    let tallas: [TallaPrendaStock]
}

// MARK: - Modelos adicionales
struct MarcaCarrito: Codable, Identifiable {
    let id: Int
    let nomMarca: String
}

struct CategoriaCarrito: Codable, Identifiable {
    let id: Int
    let nomCategoria: String
}

struct ProveedorCarrito: Codable, Identifiable {
    let id: Int
    let nomProveedor: String
}

struct GeneroCarrito: Codable, Identifiable {
    let id: Int
    let nomGenero: String
}

struct TallaCarrito: Codable, Identifiable {
    let id: Int
    let nomTalla: String
}

struct TallaPrendaStock: Codable, Identifiable {
    let id: Int
    let talla: TallaCarrito
    let stock: Int
}

// Request para crear item en carrito
struct CrearCarritoItemRequest: Codable {
    let carritoId: Int
    let prendaId: Int
    let talla: String
    let cantidad: Int
    let precioUnitario: Double
}

// Response para crear item
struct CrearCarritoItemResponse: Codable {
    let mensaje: String
    let object: CarritoItem
}

// Response para agregar/incrementar item
struct AgregarItemResponse: Codable {
    let mensaje: String
    let object: CarritoItem?
}

// Response para cantidad de items
struct CantidadItemsResponse: Codable {
    let mensaje: String
    let object: Int
}

// MARK: - Descuento Models
struct Descuento: Codable, Identifiable {
    let id: Int
    let codigo: String
    let descripcion: String
    let porcentaje: Int
    let fechaInicio: String
    let fechaFin: String
    let estado: String
}

struct AplicarCuponResponse: Codable {
    let mensaje: String
    let object: Descuento
}

// MARK: - Helper Extensions
extension Carrito {
    var estaAbierto: Bool {
        estado == "ABIERTO"
    }
    
    var estaCompletado: Bool {
        estado == "COMPLETADO"
    }
}

extension Descuento {
    var estaActivo: Bool {
        estado == "ACTIVO"
    }
    
    var porcentajeFormateado: String {
        "\(porcentaje)%"
    }
}

// MARK: - Mock data
#if DEBUG
extension Carrito {
    static let mock = Carrito(
        id: 1,
        usuarioId: 1,
        fechaCreacion: "2025-11-02T10:00:00",
        estado: "ABIERTO",
        carritoItems: [CarritoItemDetail.mock]
    )
}

extension CarritoItem {
    static let mock = CarritoItem(
        id: 1,
        carritoId: 1,
        prendaId: 2,
        talla: "M",
        cantidad: 1,
        precioUnitario: 29.0,
        createdAt: "2025-11-02T10:00:00",
        updatedAt: "2025-11-02T10:00:00"
    )
}

extension CarritoItemDetail {
    static let mock = CarritoItemDetail(
        id: 1,
        cantidad: 2,
        precioUnitario: 24.65,
        prenda: PrendaCarrito(
            id: 2,
            nombre: "Blusa Mujer Agatha Print Plomo",
            descripcion: "Blusa Mujer",
            precio: 29.0,
            activo: true,
            createdAt: "2025-10-31T05:04:34.075544",
            updatedAt: "2025-10-31T05:04:34.07557",
            imagen: ImagenPrendaCarrito(
                id: 2,
                principal: "uploads/Blusas/Blusa-Mujer-Agatha-Print-Plomo/Blusa-Mujer-Agatha-Print-PlomoP.webp",
                hover: "uploads/Blusas/Blusa-Mujer-Agatha-Print-Plomo/Blusa-Mujer-Agatha-Print-PlomoH.webp",
                img1: "uploads/Blusas/Blusa-Mujer-Agatha-Print-Plomo/Blusa-Mujer-Agatha-Print-PlomoS.webp",
                img2: "uploads/Blusas/Blusa-Mujer-Agatha-Print-Plomo/Blusa-Mujer-Agatha-Print-PlomoT.webp",
                video: "uploads/Blusas/Blusa-Mujer-Agatha-Print-Plomo/Blusa-Mujer-Agatha-Print-PlomoV.mp4"
            ),
            marca: MarcaCarrito(id: 5, nomMarca: "Nike"),
            categoria: CategoriaCarrito(id: 2, nomCategoria: "Blusas"),
            proveedor: ProveedorCarrito(id: 3, nomProveedor: "Importaciones Inca"),
            genero: GeneroCarrito(id: 2, nomGenero: "Mujer"),
            tallas: [
                TallaPrendaStock(id: 7, talla: TallaCarrito(id: 2, nomTalla: "S"), stock: 8)
            ]
        ),
        talla: TallaCarrito(id: 2, nomTalla: "S")
    )
}

extension Descuento {
    static let mock = Descuento(
        id: 1,
        codigo: "VERANO2025",
        descripcion: "Descuento de verano",
        porcentaje: 15,
        fechaInicio: "2025-01-01",
        fechaFin: "2025-12-31",
        estado: "ACTIVO"
    )
}
#endif