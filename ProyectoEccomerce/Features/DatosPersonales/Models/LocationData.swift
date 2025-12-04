import Foundation

// MARK: - Models
struct Distrito: Identifiable, Hashable {
    let id: String
    let nombre: String
    let provinciaId: String
}

struct Provincia: Identifiable, Hashable {
    let id: String
    let nombre: String
    let departamentoId: String
}

struct Departamento: Identifiable, Hashable {
    let id: String
    let nombre: String
}

// MARK: - Data Provider
struct LocationDataProvider {
    static let departamentos: [Departamento] = [
        Departamento(id: "lima", nombre: "Lima"),
        Departamento(id: "cusco", nombre: "Cusco"),
        Departamento(id: "arequipa", nombre: "Arequipa")
    ]

    static let provincias: [Provincia] = [
        // Lima
        Provincia(id: "lima-provincia", nombre: "Lima", departamentoId: "lima"),
        Provincia(id: "huaura", nombre: "Huaura", departamentoId: "lima"),
        Provincia(id: "barranca", nombre: "Barranca", departamentoId: "lima"),

        // Cusco
        Provincia(id: "cusco-provincia", nombre: "Cusco", departamentoId: "cusco"),
        Provincia(id: "urubamba", nombre: "Urubamba", departamentoId: "cusco"),
        Provincia(id: "canchis", nombre: "Canchis", departamentoId: "cusco"),

        // Arequipa
        Provincia(id: "arequipa-provincia", nombre: "Arequipa", departamentoId: "arequipa"),
        Provincia(id: "camana", nombre: "Camaná", departamentoId: "arequipa"),
        Provincia(id: "islay", nombre: "Islay", departamentoId: "arequipa")
    ]

    static let distritos: [Distrito] = [
        // Lima > Lima
        Distrito(id: "miraflores", nombre: "Miraflores", provinciaId: "lima-provincia"),
        Distrito(id: "san-isidro", nombre: "San Isidro", provinciaId: "lima-provincia"),
        Distrito(id: "barranco", nombre: "Barranco", provinciaId: "lima-provincia"),

        // Lima > Huaura
        Distrito(id: "huacho", nombre: "Huacho", provinciaId: "huaura"),
        Distrito(id: "hualmay", nombre: "Hualmay", provinciaId: "huaura"),
        Distrito(id: "santa-maria", nombre: "Santa María", provinciaId: "huaura"),

        // Lima > Barranca
        Distrito(id: "barranca-distrito", nombre: "Barranca", provinciaId: "barranca"),
        Distrito(id: "paramonga", nombre: "Paramonga", provinciaId: "barranca"),
        Distrito(id: "pativilca", nombre: "Pativilca", provinciaId: "barranca"),

        // Cusco > Cusco
        Distrito(id: "cusco-distrito", nombre: "Cusco", provinciaId: "cusco-provincia"),
        Distrito(id: "wanchaq", nombre: "Wanchaq", provinciaId: "cusco-provincia"),
        Distrito(id: "san-sebastian", nombre: "San Sebastián", provinciaId: "cusco-provincia"),

        // Cusco > Urubamba
        Distrito(id: "urubamba-distrito", nombre: "Urubamba", provinciaId: "urubamba"),
        Distrito(id: "ollantaytambo", nombre: "Ollantaytambo", provinciaId: "urubamba"),
        Distrito(id: "machu-picchu", nombre: "Machu Picchu", provinciaId: "urubamba"),

        // Cusco > Canchis
        Distrito(id: "sicuani", nombre: "Sicuani", provinciaId: "canchis"),
        Distrito(id: "tinta", nombre: "Tinta", provinciaId: "canchis"),
        Distrito(id: "marangani", nombre: "Marangani", provinciaId: "canchis"),

        // Arequipa > Arequipa
        Distrito(id: "arequipa-distrito", nombre: "Arequipa", provinciaId: "arequipa-provincia"),
        Distrito(id: "cayma", nombre: "Cayma", provinciaId: "arequipa-provincia"),
        Distrito(id: "cerro-colorado", nombre: "Cerro Colorado", provinciaId: "arequipa-provincia"),

        // Arequipa > Camaná
        Distrito(id: "camana-distrito", nombre: "Camaná", provinciaId: "camana"),
        Distrito(id: "samuel-pastor", nombre: "Samuel Pastor", provinciaId: "camana"),
        Distrito(id: "quilca", nombre: "Quilca", provinciaId: "camana"),

        // Arequipa > Islay
        Distrito(id: "mollendo", nombre: "Mollendo", provinciaId: "islay"),
        Distrito(id: "mejia", nombre: "Mejía", provinciaId: "islay"),
        Distrito(id: "islay-distrito", nombre: "Islay", provinciaId: "islay")
    ]

    // Helper methods
    static func provincias(forDepartamento departamentoId: String) -> [Provincia] {
        provincias.filter { $0.departamentoId == departamentoId }
    }

    static func distritos(forProvincia provinciaId: String) -> [Distrito] {
        distritos.filter { $0.provinciaId == provinciaId }
    }
}

// // MARK: - Guardar Dirección Request
// struct GuardarDireccionRequest: Codable {
//     let usuarioId: Int
//     let nombres: String
//     let apellidos: String
//     let dni: String
//     let telefono: String
//     let departamento: String
//     let provincia: String
//     let distrito: String
//     let calle: String
//     let detalle: String
// }

// // Response al guardar dirección
// struct GuardarDireccionResponse: Codable {
//     let mensaje: String
//     let object: DireccionGuardada
// }