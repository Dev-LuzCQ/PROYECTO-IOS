import SwiftUI

struct FavoritoProductCard: View {
    @Binding var item: FavoritoItem
    let onTap: () -> Void

    var body: some View {
        Button {
            onTap()
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                // Imagen del producto
                ZStack(alignment: .topTrailing) {
                    Image(item.productImage)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 180)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)

                    // Botón de favorito
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            item.isFavorite.toggle()
                        }
                    } label: {
                        Image(systemName: item.isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 20))
                            .foregroundColor(item.isFavorite ? Color(red: 236/255, green: 68/255, blue: 102/255) : .gray)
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
                    Text(item.productName)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .frame(height: 36)

                    // Categoría
                    Text(item.category)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .lineLimit(1)

                    // Precios
                    HStack(spacing: 6) {
                        // Precio original tachado (si existe)
                        if let originalPrice = item.originalPrice {
                            Text("S/ \(String(format: "%.2f", originalPrice))")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                                .strikethrough(true, color: .secondary)
                        }

                        // Precio actual
                        Text("S/ \(String(format: "%.2f", item.currentPrice))")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(Color(red: 236/255, green: 68/255, blue: 102/255))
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
        FavoritoProductCard(
            item: .constant(FavoritoItem.mock[0]),
            onTap: { print("Product tapped") }
        )

        FavoritoProductCard(
            item: .constant(FavoritoItem.mock[1]),
            onTap: { print("Product tapped") }
        )
    }
    .padding()
}
