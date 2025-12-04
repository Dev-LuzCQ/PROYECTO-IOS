import Foundation
import SwiftUI
import Combine

@MainActor
class CarritoViewModel: ObservableObject {
    @Published var carritoItems: [CarritoItemDetail] = []
    @Published var descuentoAplicado: Descuento?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let carritoService = CarritoService.shared
     var carritoId: Int?
    
    // MARK: - Computed Properties
    var carritoVacio: Bool {
        carritoItems.isEmpty
    }
    
    var subtotal: Double {
        carritoItems.reduce(0) { $0 + $1.subtotal }
    }
    
    var subtotalFormateado: String {
        String(format: "S/ %.2f", subtotal)
    }
    
    var cantidadTotal: Int {
        carritoItems.reduce(0) { $0 + $1.cantidad }
    }
    
    var descuentoMonto: Double {
        guard let descuento = descuentoAplicado else { return 0 }
        return subtotal * (Double(descuento.porcentaje) / 100.0)
    }
    
    var totalFinal: Double {
        subtotal - descuentoMonto
    }
    
    // MARK: - Fetch Carrito
    func fetchCarrito() async {
        isLoading = true
        errorMessage = nil
        
        do {
            // 1. Obtener ID del usuario
            let usuarioId = try await carritoService.getUsuarioId()
            
            // 2. Buscar carrito abierto
            guard let carrito = try await carritoService.getCarritoAbierto(usuarioId: usuarioId) else {
                // Si no hay carrito, crear uno nuevo
                let nuevoCarrito = try await carritoService.crearCarrito(usuarioId: usuarioId)
                self.carritoId = nuevoCarrito.id
                self.carritoItems = []
                isLoading = false
                return
            }
            
            // 3. Obtener detalle completo del carrito con items
            self.carritoId = carrito.id
            let carritoDetalle = try await carritoService.getCarritoDetalle(carritoId: carrito.id)
            self.carritoItems = carritoDetalle.carritoItems
            
            isLoading = false
            
        } catch {
            print("❌ Error fetching carrito: \(error)")
            errorMessage = "No se pudo cargar el carrito"
            isLoading = false
        }
    }
    
    // MARK: - ✅ Incrementar Cantidad (CON VALIDACIÓN DE STOCK)
    func incrementarCantidad(item: CarritoItemDetail) async {
        isLoading = true
        
        do {
            // ✅ 1. VALIDAR STOCK DISPONIBLE
            let stockDisponible = getStockDisponible(for: item)
            
            guard item.cantidad < stockDisponible else {
                errorMessage = "Stock insuficiente. Solo quedan \(stockDisponible) unidades disponibles."
                isLoading = false
                return
            }
            
            let nuevaCantidad = item.cantidad + 1
            
            // ✅ 2. Actualizar cantidad en el backend
            try await carritoService.actualizarCantidadItem(
                itemId: item.id,
                cantidad: nuevaCantidad
            )
            
            // ✅ 3. Restar stock
            try await carritoService.restarStock(
                prendaId: item.prenda.id,
                tallaId: item.talla.id,
                cantidad: 1
            )
            
            print("✅ Cantidad incrementada: \(nuevaCantidad)")
            
            // ✅ 4. Actualizar UI localmente (optimista)
            if let index = carritoItems.firstIndex(where: { $0.id == item.id }) {
                carritoItems[index].cantidad = nuevaCantidad
            }
            
            // ✅ 5. Recargar carrito para tener datos actualizados
            await fetchCarrito()
            
        } catch {
            print("❌ Error al incrementar cantidad: \(error)")
            errorMessage = "No se pudo actualizar la cantidad"
            // Revertir cambio si falla
            await fetchCarrito()
        }
        
        isLoading = false
    }
    
    // MARK: - ✅ Decrementar Cantidad
    func decrementarCantidad(item: CarritoItemDetail) async {
        guard item.cantidad > 1 else {
            // Si la cantidad es 1, mejor eliminarlo
            _ = await eliminarItem(item: item)
            return
        }
        
        isLoading = true
        
        do {
            let nuevaCantidad = item.cantidad - 1
            
            // 1. Actualizar cantidad en el backend
            try await carritoService.actualizarCantidadItem(
                itemId: item.id,
                cantidad: nuevaCantidad
            )
            
            // 2. Sumar stock (devolver al inventario)
            try await carritoService.sumarStock(
                prendaId: item.prenda.id,
                tallaId: item.talla.id,
                cantidad: 1
            )
            
            print("✅ Cantidad decrementada: \(nuevaCantidad)")
            
            // 3. Actualizar UI localmente
            if let index = carritoItems.firstIndex(where: { $0.id == item.id }) {
                carritoItems[index].cantidad = nuevaCantidad
            }
            
            // 4. Recargar carrito
            await fetchCarrito()
            
        } catch {
            print("❌ Error al decrementar cantidad: \(error)")
            errorMessage = "No se pudo actualizar la cantidad"
            await fetchCarrito()
        }
        
        isLoading = false
    }
    
    // MARK: - ✅ Eliminar Item
    func eliminarItem(item: CarritoItemDetail) async -> Bool {
        isLoading = true
        
        do {
            // 1. Devolver stock completo
            try await carritoService.sumarStock(
                prendaId: item.prenda.id,
                tallaId: item.talla.id,
                cantidad: item.cantidad
            )
            
            // 2. Eliminar item del carrito
            try await carritoService.eliminarCarritoItem(itemId: item.id)
            
            print("✅ Item eliminado del carrito")
            
            // 3. Actualizar UI
            carritoItems.removeAll { $0.id == item.id }
            
            // 4. Recargar carrito
            await fetchCarrito()
            
            isLoading = false
            return true
            
        } catch {
            print("❌ Error al eliminar item: \(error)")
            errorMessage = "No se pudo eliminar el producto"
            isLoading = false
            return false
        }
    }
    
    // MARK: - ✅ Obtener Stock Disponible (NUEVA FUNCIÓN)
    /// Obtiene el stock disponible para un item específico
    /// - Parameter item: Item del carrito
    /// - Returns: Cantidad de stock disponible
    private func getStockDisponible(for item: CarritoItemDetail) -> Int {
        // Buscar en las tallas de la prenda el stock disponible
        if let tallaStock = item.prenda.tallas.first(where: { $0.talla.id == item.talla.id }) {
            return tallaStock.stock
        }
        return 0
    }
    
    // MARK: - Aplicar Cupón
    func aplicarCupon(codigo: String) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        do {
            let usuarioId = try await carritoService.getUsuarioId()
            let descuento = try await carritoService.aplicarCupon(
                usuarioId: usuarioId,
                codigoCupon: codigo
            )
            
            self.descuentoAplicado = descuento
            print("✅ Cupón aplicado: \(descuento.codigo) - \(descuento.porcentaje)%")
            
            isLoading = false
            return true
            
        } catch {
            print("❌ Error al aplicar cupón: \(error)")
            errorMessage = "Cupón inválido o expirado"
            isLoading = false
            return false
        }
    }
}
