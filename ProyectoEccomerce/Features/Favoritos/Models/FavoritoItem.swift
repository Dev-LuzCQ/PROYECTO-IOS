import Foundation

struct FavoritoItem: Identifiable, Hashable {
    let id: String
    let productName: String
    let productImage: String
    let category: String
    let originalPrice: Double?
    let currentPrice: Double
    var isFavorite: Bool

    init(id: String = UUID().uuidString,
         productName: String,
         productImage: String,
         category: String,
         originalPrice: Double? = nil,
         currentPrice: Double,
         isFavorite: Bool = true) {
        self.id = id
        self.productName = productName
        self.productImage = productImage
        self.category = category
        self.originalPrice = originalPrice
        self.currentPrice = currentPrice
        self.isFavorite = isFavorite
    }
}

// MARK: - Mock Data
extension FavoritoItem {
    static let mock: [FavoritoItem] = [
        FavoritoItem(
            productName: "Blusa Mujer Agatha Print Plomo",
            productImage: "product_casaca_mujer_beige",
            category: "Tapshop Mujer",
            originalPrice: 49.90,
            currentPrice: 43.95
        ),
        FavoritoItem(
            productName: "Blusa Mujer Alice Medium Wash",
            productImage: "product_casaca_mujer_beige",
            category: "Tapshop Mujer",
            originalPrice: 49.90,
            currentPrice: 43.95
        ),
        FavoritoItem(
            productName: "Blusa Mujer Betsa Blanco",
            productImage: "product_casaca_mujer_beige",
            category: "Tapshop Mujer",
            currentPrice: 43.95
        ),
        FavoritoItem(
            productName: "Blusa Mujer Nataniel Negro",
            productImage: "product_casaca_mujer_beige",
            category: "Tapshop Mujer",
            currentPrice: 43.95
        ),
        FavoritoItem(
            productName: "Blusa Mujer Agatha Print Plomo",
            productImage: "product_casaca_mujer_beige",
            category: "Tapshop Mujer",
            originalPrice: 49.90,
            currentPrice: 43.95
        ),
        FavoritoItem(
            productName: "Blusa Mujer Alice Medium Wash",
            productImage: "product_casaca_mujer_beige",
            category: "Tapshop Mujer",
            currentPrice: 43.95
        )
    ]
}
