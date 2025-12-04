import Foundation
import Combine

@MainActor
final class FavoritosManager: ObservableObject {
    static let shared = FavoritosManager()

    @Published private(set) var favoritos: Set<Int> = []
    @Published private(set) var favoritosProducts: [Product] = []

    private let userDefaultsKey = "com.mixmatch.favoritos"

    private init() {
        loadFavoritos()
    }

    // MARK: - Public Methods

    func isFavorite(_ productId: Int) -> Bool {
        return favoritos.contains(productId)
    }

    func toggleFavorite(_ product: Product) {
        if favoritos.contains(product.id) {
            removeFavorite(product.id)
        } else {
            addFavorite(product)
        }
    }

    func addFavorite(_ product: Product) {
        favoritos.insert(product.id)

        // Agregar el producto a la lista si no existe
        if !favoritosProducts.contains(where: { $0.id == product.id }) {
            favoritosProducts.append(product)
        }

        saveFavoritos()
    }

    func removeFavorite(_ productId: Int) {
        favoritos.remove(productId)
        favoritosProducts.removeAll { $0.id == productId }
        saveFavoritos()
    }

    func clearAllFavorites() {
        favoritos.removeAll()
        favoritosProducts.removeAll()
        saveFavoritos()
    }

    // MARK: - Persistence

    private func saveFavoritos() {
        do {
            // Guardar solo los IDs en UserDefaults
            let idsArray = Array(favoritos)
            let data = try JSONEncoder().encode(idsArray)
            UserDefaults.standard.set(data, forKey: userDefaultsKey)

            // Guardar los productos completos
            let productsKey = "\(userDefaultsKey).products"
            let productsData = try JSONEncoder().encode(favoritosProducts)
            UserDefaults.standard.set(productsData, forKey: productsKey)
        } catch {
            print("Error saving favoritos: \(error)")
        }
    }

    private func loadFavoritos() {
        // Cargar IDs
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let idsArray = try? JSONDecoder().decode([Int].self, from: data) {
            favoritos = Set(idsArray)
        }

        // Cargar productos completos
        let productsKey = "\(userDefaultsKey).products"
        if let productsData = UserDefaults.standard.data(forKey: productsKey),
           let products = try? JSONDecoder().decode([Product].self, from: productsData) {
            favoritosProducts = products
        }
    }

    // MARK: - Computed Properties

    var favoritosCount: Int {
        return favoritos.count
    }

    var hasFavorites: Bool {
        return !favoritos.isEmpty
    }
}
