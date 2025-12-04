import SwiftUI

struct CarritoView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var coordinator: AppCoordinator
    @StateObject private var viewModel = CarritoViewModel()
    
    @State private var showSheetDescuento = false
    @State private var itemToDelete: CarritoItemDetail?
    @State private var showDeleteAlert = false
    
    var body: some View {
        ZStack {
            if viewModel.isLoading {
                ProgressView("Cargando carrito...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = viewModel.errorMessage {
                errorView(message: error)
            } else if viewModel.carritoVacio {
                emptyCartView()
            } else {
                cartContentView()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("Mi Carrito")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    coordinator.push(.home)
                } label: {
                    Image(systemName: "house")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.primary)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(Color(.systemGray6)))
                }
            }
        }
        .toolbarBackground(Color(.systemBackground), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .background(Color(.systemBackground))
        .task {
            await viewModel.fetchCarrito()
        }
        .alert("Eliminar producto", isPresented: $showDeleteAlert) {
            Button("Cancelar", role: .cancel) { }
            Button("Eliminar", role: .destructive) {
                if let item = itemToDelete {
                    Task {
                        let success = await viewModel.eliminarItem(item: item)
                        if success {
                            itemToDelete = nil
                        }
                    }
                }
            }
        } message: {
            Text("¿Estás seguro de que deseas eliminar este producto del carrito?")
        }
        .sheet(isPresented: $showSheetDescuento) {
            SheetDescuento(
                subtotalOriginal: viewModel.subtotal,
                shippingCost: 0.0,
                descuentoAplicado: viewModel.descuentoAplicado,
                carritoId: viewModel.carritoId ?? 0, // 🆕 Pasa el carritoId
                onContinue: { carritoId in
                    // 🆕 Navega a DatosPersonalesView
                    coordinator.push(.datosPersonales(carritoId: carritoId))
                }
            )
        }
        .refreshable {
            await viewModel.fetchCarrito()
        }
    }
    
    // MARK: - Cart Content View
    private func cartContentView() -> some View {
        VStack(spacing: 0) {
            // Contenido scrolleable
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(viewModel.carritoItems.indices, id: \.self) { index in
                        cartRow(item: viewModel.carritoItems[index])
                        
                        if index != viewModel.carritoItems.indices.last {
                            Divider()
                                .padding(.leading, 80)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 120)
            }
            
            // Botón fijo inferior
            VStack(spacing: 12) {
                // Resumen rápido
                HStack {
                    Text("Subtotal (\(viewModel.cantidadTotal) items)")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(viewModel.subtotalFormateado)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.primary)
                }
                .padding(.horizontal, 16)
                
                PrimaryButton("Continuar") {
                    showSheetDescuento = true
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
            }
            .background(
                Color(.systemBackground)
                    .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: -2)
                    .ignoresSafeArea(edges: .bottom)
            )
        }
    }
    
    // ... resto del código sin cambios ...
    
    // MARK: - Cart Row
    private func cartRow(item: CarritoItemDetail) -> some View {
        HStack(alignment: .top, spacing: 12) {
            // Botón eliminar
            Button {
                itemToDelete = item
                showDeleteAlert = true
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 16))
                    .foregroundColor(.red)
                    .frame(width: 24, height: 24, alignment: .top)
            }
            .padding(.top, 8)
            
            // Imagen producto
            AsyncImage(url: URL(string: "http://localhost:8080/\(item.prenda.imagen.principal)")) { phase in
                switch phase {
                case .empty:
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .overlay(ProgressView())
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .overlay(
                            Image(systemName: "photo")
                                .foregroundColor(.gray)
                        )
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 80, height: 100)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            
            // Texto + stepper
            VStack(alignment: .leading, spacing: 8) {
                Text(item.prenda.nombre)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(2)
                
                // Info adicional
                HStack(spacing: 8) {
                    Text("Talla: \(item.talla.nomTalla)")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    
                    Text("•")
                        .foregroundColor(.secondary)
                    
                    Text(item.prenda.marca.nomMarca)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                HStack(alignment: .center, spacing: 12) {
                    // Stepper de cantidad
                    quantityStepper(
                        item: item,
                        quantity: item.cantidad,
                        onMinus: {
                            Task {
                                await viewModel.decrementarCantidad(item: item)
                            }
                        },
                        onPlus: {
                            Task {
                                await viewModel.incrementarCantidad(item: item)
                            }
                        }
                    )
                    
                    Spacer(minLength: 0)
                    
                    // Precio
                    priceTag(
                        original: item.prenda.precio,
                        actual: item.precioUnitario,
                        cantidad: item.cantidad
                    )
                }
            }
        }
        .padding(.vertical, 16)
    }
    
    // MARK: - Quantity Stepper
    private func quantityStepper(
        item: CarritoItemDetail,
        quantity: Int,
        onMinus: @escaping () -> Void,
        onPlus: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 12) {
            Button(action: onMinus) {
                Image(systemName: "minus")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(quantity > 1 ? .primary : .gray)
                    .frame(width: 20, height: 20)
            }
            .disabled(quantity <= 1 || viewModel.isLoading)
            
            Text("\(quantity)")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.primary)
                .frame(minWidth: 20)
            
            Button(action: onPlus) {
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.primary)
                    .frame(width: 20, height: 20)
            }
            .disabled(viewModel.isLoading)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(.systemGray4), lineWidth: 1)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color(.systemGray6)))
        )
    }
    
    // MARK: - Price Tag
    private func priceTag(original: Double, actual: Double, cantidad: Int) -> some View {
        VStack(alignment: .trailing, spacing: 2) {
            // Si hay descuento, mostrar precio original tachado
            if original != actual {
                Text("S/ \(String(format: "%.2f", original))")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                    .strikethrough()
            }
            
            // Precio actual por item
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("S/")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(brandPrimary)
                Text(String(format: "%.2f", actual))
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.primary)
            }
            
            // Total por item (precio x cantidad)
            if cantidad > 1 {
                Text("Total: S/ \(String(format: "%.2f", actual * Double(cantidad)))")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.green)
            }
        }
    }
    
    // MARK: - Empty Cart View
    private func emptyCartView() -> some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "cart")
                .font(.system(size: 80))
                .foregroundColor(.gray.opacity(0.5))
            
            VStack(spacing: 8) {
                Text("Tu carrito está vacío")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text("Agrega productos para comenzar tu compra")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button {
                coordinator.push(.home)
            } label: {
                Text("Explorar productos")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(brandPrimary)
                    )
            }
            
            Spacer()
        }
        .padding()
    }
    
    // MARK: - Error View
    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(.gray)
            
            Text(message)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Reintentar") {
                Task {
                    await viewModel.fetchCarrito()
                }
            }
            .buttonStyle(.bordered)
        }
        .padding()
    }
    
    // MARK: - Helpers
    private var brandPrimary: Color {
        Color(red: 236/255, green: 68/255, blue: 102/255)
    }
}

#Preview {
    NavigationStack {
        CarritoView()
            .environmentObject(AppCoordinator())
    }
}
