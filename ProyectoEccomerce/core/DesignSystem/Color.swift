import SwiftUI

extension Color {
    // MARK: - Rose Colors
    static let rose50 = Color(hex: "#fff1f2")
    static let rose100 = Color(hex: "#ffe4e6")
    static let rose200 = Color(hex: "#fecdd3")
    static let rose300 = Color(hex: "#fda4af")
    static let rose400 = Color(hex: "#fb7185")
    static let rose500 = Color(hex: "#f43f5e")
    static let rose600 = Color(hex: "#e11d48")
    static let rose700 = Color(hex: "#be123c")
    static let rose800 = Color(hex: "#9f1239")
    static let rose900 = Color(hex: "#881337")
    static let rose950 = Color(hex: "#4c0519")
    
    // MARK: - Brand Colors (usando rose600 como principal)
    static let brandPrimary = rose600 // #e11d48 (236, 68, 102)
    static let brandPrimaryLight = rose500
    static let brandPrimaryDark = rose700
    
    // Helper para crear Color desde hex
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}