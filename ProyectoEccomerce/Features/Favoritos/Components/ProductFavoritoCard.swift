import SwiftUI

struct ProductFavoritoCard: View {
    let product: Product
    let onTap: () -> Void
    @ObservedObject private var favoritosManager = FavoritosManager.shared

    var body: some View {
        Button {
            onTap()
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                // Imagen del producto
                ZStack(alignment: .topTrailing) {
                    AsyncImage(url: product.imageURL) { phase in
                        switch phase {
                        case .empty:
                            Rectangle()
                                .fill(Color(.systemGray6))
                                .overlay(ProgressView())
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        case .failure:
                            Rectangle()
                                .fill(Color(.systemGray6))
                                .overlay(
                                    Image(systemName: "photo")
                                        .foregroundColor(.gray)
                                )
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .frame(height: 180)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .clipped()

                    // Botón de favorito
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            favoritosManager.toggleFavorite(product)
                        }
                    } label: {
                        Image(systemName: favoritosManager.isFavorite(product.id) ? "heart.fill" : "heart")
                            .font(.system(size: 20))
                            .foregroundColor(favoritosManager.isFavorite(product.id) ? Color.brandPrimary : .gray)
                            .frame(width: 36, height: 36)
                            .background(
                                Circle()
                                    .fill(Color.white)
                                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                            )
                    }
                    .buttonStyle(.plain)
                    .padding(8)
                }

                // Información del producto
                VStack(alignment: .leading, spacing: 6) {
                    // Nombre del producto
                    Text(product.nombre)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .frame(height: 36)

                    // Marca
                    Text(product.marca)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .lineLimit(1)

                    // Precios
                    HStack(spacing: 6) {
                        // Precio con descuento (si existe)
                        if let precioDescuento = product.precioConDescuento {
                            Text("S/ \(String(format: "%.2f", precioDescuento))")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(Color.brandPrimary)

                            // Precio original tachado
                            Text("S/ \(String(format: "%.2f", product.precio))")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                                .strikethrough(true, color: .secondary)
                        } else {
                            // Precio normal
                            Text("S/ \(String(format: "%.2f", product.precio))")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(Color.brandPrimary)
                        }
                    }
                }
                .padding(.top, 8)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
#Preview {
    LazyVGrid(columns: [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ], spacing: 16) {
        ProductFavoritoCard(
            product: Product(
                id: 1,
                nombre: "Blusa Mujer Agatha Print Plomo",
                precio: 49.90,
                descuentoAplicado: 12,
                marca: "Tapshop",
                imagenPrincipal: nil,
                imagenHover: nil,
                tipoDescuento: nil
            ),
            onTap: { print("Product tapped") }
        )

        ProductFavoritoCard(
            product: Product(
                id: 2,
                nombre: "Casaca Mujer Beige",
                precio: 89.90,
                descuentoAplicado: nil,
                marca: "Fashion",
                imagenPrincipal: nil,
                imagenHover: nil,
                tipoDescuento: nil
            ),
            onTap: { print("Product tapped") }
        )
    }
    .padding()
}
