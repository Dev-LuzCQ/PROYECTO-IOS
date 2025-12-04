import SwiftUI

enum FavoritoFilter: String, CaseIterable {
    case todos = "Todos"
    case nuevo = "Nuevo"
    case masPopular = "Mas Popular"
    case masBarato = "Mas barato"

    var displayText: String {
        return self.rawValue
    }
}

struct FavoritosView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var coordinator: AppCoordinator
    @ObservedObject private var favoritosManager = FavoritosManager.shared
    @State private var searchText: String = ""
    @State private var selectedFilter: FavoritoFilter = .todos

    // Grid columns
    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    // Computed property para filtrar productos
    private var filteredProducts: [Product] {
        var products = favoritosManager.favoritosProducts

        // Filtrar por búsqueda
        if !searchText.isEmpty {
            products = products.filter { product in
                product.nombre.localizedCaseInsensitiveContains(searchText) ||
                product.marca.localizedCaseInsensitiveContains(searchText)
            }
        }

        // Ordenar según filtro seleccionado
        switch selectedFilter {
        case .todos:
            return products
        case .nuevo:
            // Si tuvieras fecha de agregado, ordenar por fecha
            return products
        case .masPopular:
            // Si tuvieras popularidad, ordenar por popularidad
            return products
        case .masBarato:
            return products.sorted { $0.precio < $1.precio }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header decorativo
            HStack {
                Spacer()

                Text("Favoritos")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)

                Spacer()
            }
            .padding(.vertical, 16)
            .background(Color(.systemBackground))

            Divider()

            // Header con búsqueda
            VStack(spacing: 16) {
                // Barra de búsqueda con carrito
                HStack(spacing: 12) {
                    HStack(spacing: 12) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                            .font(.system(size: 18))

                        TextField("", text: $searchText)
                            .foregroundColor(.primary)
                            .font(.system(size: 16))
                            .placeholder(when: searchText.isEmpty) {
                                Text("Buscar")
                                    .foregroundColor(Color(.placeholderText))
                                    .font(.system(size: 16))
                            }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(Color(.systemGray6))
                    )

                    // Botón de carrito
                    Button {
                        coordinator.push(.carrito)
                    } label: {
                        Image(systemName: "cart.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.primary)
                            .frame(width: 44, height: 44)
                            .background(Color(.systemGray6))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 16)

                // Filtros
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(FavoritoFilter.allCases, id: \.self) { filter in
                            FilterChip(
                                title: filter.displayText,
                                isSelected: selectedFilter == filter,
                                action: {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedFilter = filter
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.top, 16)
            .padding(.bottom, 12)
            .background(Color(.systemBackground))

            Divider()

            // Grid de productos
            ScrollView {
                if filteredProducts.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "heart.slash")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)

                        Text("No tienes favoritos")
                            .font(.title3)
                            .fontWeight(.semibold)

                        Text("Agrega productos a tus favoritos para verlos aquí")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.top, 100)
                } else {
                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(filteredProducts) { product in
                            ProductFavoritoCard(
                                product: product,
                                onTap: {
                                    coordinator.push(.prendaDetail(
                                        productId: product.id,
                                        descuento: product.descuentoAplicado ?? 0
                                    ))
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 20)
                }
            }
            .background(Color(.systemBackground))
        }
        .background(Color(.systemBackground))
    }
}

// MARK: - Filter Chip
private struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected
                              ? Color(red: 236/255, green: 68/255, blue: 102/255)
                              : Color(.systemGray6))
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        FavoritosView()
            .environmentObject(AppCoordinator())
    }
}
