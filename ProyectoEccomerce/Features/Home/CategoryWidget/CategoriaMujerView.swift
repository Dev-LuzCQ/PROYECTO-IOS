import SwiftUI

// MARK: - Estado de navegación para subcategorías
enum MujerSubcategoryState {
    case list
    case productDetail(subcategory: String)
}

struct CategoriaMujerView: View {
        @EnvironmentObject var coordinator: AppCoordinator

    let onBack: () -> Void
    
    @State private var currentState: MujerSubcategoryState = .list

    let subcategories: [SubcategoryItem] = MujerCategory.allCases.map { category in
        SubcategoryItem(
            name: category.rawValue,
            productCount: category.cantidad,
            imageName: category.nombreImagen,
            imagePosition: category.imagePosition
        )
    }
    
    var body: some View {
        Group {
            switch currentState {
            case .list:
                // Lista de subcategorías
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(subcategories) { subcategory in
                            SubcategoryCard(
                            subcategory: subcategory,
                                category: "Mujer"  // ✅ Pasar la categoría
                            )
                            .environmentObject(coordinator)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                }
                
            case .productDetail(let subcategory):
                // Vista de productos de la subcategoría
                CategoryProductsView(
                    category: "Mujer",
                    subcategory: subcategory,
                    onBack: {
                        withAnimation {
                            currentState = .list
                        }
                    }
                )
                .transition(.move(edge: .trailing))
            }
        }
    }
}

#Preview {
    CategoriaMujerView(onBack: {})
}