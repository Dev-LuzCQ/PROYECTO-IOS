// import Foundation

// // MARK: - Datos Personales Models

// // MARK: - DatosPersonales (Estado del formulario)
// struct DatosPersonales: Codable {
//     var correo: String
//     var nombre: String
//     var apellidos: String
//     var documento: String
//     var telefono: String
//     var deseaFactura: Bool
//     var novedades: Bool
//     var acepta: Bool
//     var departamento: String
//     var provincia: String
//     var distrito: String
//     var calle: String
//     var detalle: String
//     var guardarData1: Bool
//     var guardarData2: Bool
    
//     // ✅ Validación: Solo el checkbox "acepta" es obligatorio
//     var esValido: Bool {
//         acepta
//     }
    
//     // ✅ Inicializador con valores por defecto
//     init(
//         correo: String = "",
//         nombre: String = "",
//         apellidos: String = "",
//         documento: String = "",
//         telefono: String = "",
//         deseaFactura: Bool = false,
//         novedades: Bool = false,
//         acepta: Bool = false,
//         departamento: String = "",
//         provincia: String = "",
//         distrito: String = "",
//         calle: String = "",
//         detalle: String = "",
//         guardarData1: Bool = false,
//         guardarData2: Bool = false
//     ) {
//         self.correo = correo
//         self.nombre = nombre
//         self.apellidos = apellidos
//         self.documento = documento
//         self.telefono = telefono
//         self.deseaFactura = deseaFactura
//         self.novedades = novedades
//         self.acepta = acepta
//         self.departamento = departamento
//         self.provincia = provincia
//         self.distrito = distrito
//         self.calle = calle
//         self.detalle = detalle
//         self.guardarData1 = guardarData1
//         self.guardarData2 = guardarData2
//     }
// }

// // MARK: - Dirección Guardada

// // Response para obtener direcciones guardadas
// struct DireccionesResponse: Codable {
//     let mensaje: String
//     let object: [DireccionGuardada]
// }

// // Modelo de dirección guardada
// struct DireccionGuardada: Codable, Identifiable {
//     let id: Int
//     let nombres: String?
//     let apellidos: String?
//     let dni: String?
//     let telefono: String?
//     let departamento: String?
//     let provincia: String?
//     let distrito: String?
//     let calle: String?
//     let detalle: String?
//     let usuarioId: Int
// }

// // MARK: - Venta Models

// // Request para crear venta
// struct CrearVentaRequest: Codable {
//     let usuarioId: Int
//     let estado: String // "PENDIENTE", "COMPLETADO", "CANCELADO"
// }

// // Response al crear venta
// struct CrearVentaResponse: Codable {
//     let mensaje: String
//     let object: Venta
// }

// // Modelo de Venta
// struct Venta: Codable, Identifiable {
//     let id: Int
//     let usuarioId: Int
//     let estado: String
//     let fechaCreacion: String?
//     let fechaActualizacion: String?
// }

// // Response para obtener segunda venta pendiente
// struct SegundaVentaPendienteResponse: Codable {
//     let mensaje: String
//     let object: Int? // ID de la venta pendiente
// }

// // MARK: - Carrito a Venta Detalle

// // Request para pasar carrito a venta_detalle
// struct CarritoDetalleRequest: Codable {
//     let ventaId: Int
//     let carritoId: Int
// }

// // ❌ ELIMINADO: CarritoDetalleResponse ya está definido en CarritoModels.swift

// // MARK: - Validaciones Helper

// struct ValidacionDatos {
//     // Valida formato de correo
//     static func esCorreoValido(_ correo: String) -> Bool {
//         let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
//         let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
//         return emailPredicate.evaluate(with: correo)
//     }
    
//     // Valida que el documento tenga 8 dígitos
//     static func esDocumentoValido(_ documento: String) -> Bool {
//         let soloNumeros = documento.filter { $0.isNumber }
//         return soloNumeros.count == 8
//     }
    
//     // Valida que el teléfono tenga 9 dígitos
//     static func esTelefonoValido(_ telefono: String) -> Bool {
//         let soloNumeros = telefono.filter { $0.isNumber }
//         return soloNumeros.count == 9
//     }
    
//     // Formatea teléfono: 900818835 → "900 818 835"
//     static func formatearTelefono(_ telefono: String) -> String {
//         let soloNumeros = telefono.filter { $0.isNumber }
//         guard soloNumeros.count <= 9 else { return telefono }
        
//         var formateado = ""
//         for (index, char) in soloNumeros.enumerated() {
//             if index == 3 || index == 6 {
//                 formateado.append(" ")
//             }
//             formateado.append(char)
//         }
//         return formateado
//     }
    
//     // Limita texto a un máximo de caracteres
//     static func limitarTexto(_ texto: String, maximo: Int) -> String {
//         return String(texto.prefix(maximo))
//     }
// }

// // MARK: - Extensions Helper

// extension DatosPersonales {
//     // Formatea el teléfono automáticamente
//     mutating func aplicarFormatoTelefono() {
//         self.telefono = ValidacionDatos.formatearTelefono(telefono)
//     }
    
//     // Valida correo electrónico
//     var esCorreoValido: Bool {
//         ValidacionDatos.esCorreoValido(correo)
//     }
    
//     // Valida documento
//     var esDocumentoValido: Bool {
//         ValidacionDatos.esDocumentoValido(documento)
//     }
    
//     // Valida teléfono
//     var esTelefonoValido: Bool {
//         ValidacionDatos.esTelefonoValido(telefono)
//     }
// }

// // MARK: - Mock Data
// #if DEBUG
// extension DatosPersonales {
//     static let mock = DatosPersonales(
//         correo: "john.doe@example.com",
//         nombre: "John",
//         apellidos: "Doe",
//         documento: "12345678",
//         telefono: "900 818 835",
//         deseaFactura: false,
//         novedades: true,
//         acepta: true,
//         departamento: "Lima",
//         provincia: "Lima",
//         distrito: "Miraflores",
//         calle: "Av. Larco 1234",
//         detalle: "Dpto 301",
//         guardarData1: true,
//         guardarData2: false
//     )
// }

// extension DireccionGuardada {
//     static let mock = DireccionGuardada(
//         id: 1,
//         nombres: "John",
//         apellidos: "Doe",
//         dni: "12345678",
//         telefono: "900818835",
//         departamento: "Lima",
//         provincia: "Lima",
//         distrito: "Miraflores",
//         calle: "Av. Larco 1234",
//         detalle: "Dpto 301",
//         usuarioId: 1
//     )
// }

// extension Venta {
//     static let mock = Venta(
//         id: 1,
//         usuarioId: 1,
//         estado: "PENDIENTE",
//         fechaCreacion: "2025-11-02T10:00:00",
//         fechaActualizacion: "2025-11-02T10:00:00"
//     )
// }
// #endif



import Foundation

struct DatosPersonalesModel {
    // MARK: - Datos Personales
    var correo: String = ""
    var nombre: String = ""
    var apellidos: String = ""
    var documento: String = ""
    var telefono: String = ""
    
    // MARK: - Dirección
    var departamento: String = ""
    var provincia: String = ""
    var distrito: String = ""
    var calle: String = ""
    var detalle: String = ""
    
    // MARK: - Checkboxes
    var acepta: Bool = false
    var guardarData1: Bool = false
    var guardarData2: Bool = false
    
    // MARK: - Validaciones
    var esCorreoValido: Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: correo)
    }
    
    var esDocumentoValido: Bool {
        return documento.count == 8
    }
    
    var esTelefonoValido: Bool {
        let telefonoSinEspacios = telefono.replacingOccurrences(of: " ", with: "")
        return telefonoSinEspacios.count == 9
    }
}

// MARK: - Validaciones Helper
struct ValidacionDatos {
    // Limita texto a un máximo de caracteres
    static func limitarTexto(_ texto: String, maximo: Int) -> String {
        return String(texto.prefix(maximo))
    }
    
    // Formatea teléfono: 900818835 → "900 818 835"
    static func formatearTelefono(_ telefono: String) -> String {
        let soloNumeros = telefono.filter { $0.isNumber }
        guard soloNumeros.count <= 9 else { return telefono }
        
        var formateado = ""
        for (index, char) in soloNumeros.enumerated() {
            if index == 3 || index == 6 {
                formateado.append(" ")
            }
            formateado.append(char)
        }
        return formateado
    }
}