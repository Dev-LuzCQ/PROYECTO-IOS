import SwiftUI

struct SheetDescuento: View {
    // Precios que vienen del carrito
    let subtotalOriginal: Double
    let shippingCost: Double
    let descuentoAplicado: Descuento?
    let carritoId: Int // 🆕 Agregado
    @EnvironmentObject var coordinator: AppCoordinator
    
    // Cierre del sheet y siguiente paso
    let onContinue: (Int) -> Void // 🆕 CAMBIADO: Ahora recibe el carritoId
    
    @Environment(\.dismiss) private var dismiss
    
    // Computed properties
    private var montoDescuento: Double {
        guard let descuento = descuentoAplicado else { return 0 }
        return subtotalOriginal * (Double(descuento.porcentaje) / 100.0)
    }
    
    private var subtotalConDescuento: Double {
        subtotalOriginal - montoDescuento
    }
    
    private var totalFinal: Double {
        subtotalConDescuento + shippingCost
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Handle del sheet
            Capsule()
                .fill(Color(.systemGray4))
                .frame(width: 40, height: 5)
                .padding(.top, 12)
            
            // Contenido
            VStack(alignment: .leading, spacing: 16) {
                
                // Título
                Text("Resumen del pedido")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
                    .padding(.top, 8)
                
                // Si hay descuento aplicado, mostrarlo
                if let descuento = descuentoAplicado {
                    HStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.green)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Cupón aplicado")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.primary)
                            
                            Text("\(descuento.codigo) - \(descuento.descripcion)")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Text("\(descuento.porcentaje)% OFF")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.green)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(Color.green.opacity(0.1))
                            )
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.green.opacity(0.05))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.green.opacity(0.3), lineWidth: 1)
                            )
                    )
                }
                
                // Resumen de totales
                VStack(spacing: 12) {
                    rowPrecio(
                        label: "Subtotal",
                        value: subtotalOriginal
                    )
                    
                    // Mostrar descuento si existe
                    if descuentoAplicado != nil {
                        rowPrecio(
                            label: "Descuento",
                            value: -montoDescuento,
                            color: .green
                        )
                    }
                    
                    rowPrecio(
                        label: "Envío",
                        value: shippingCost,
                        valueText: shippingCost == 0 ? "Gratis" : nil
                    )
                    
                    // Línea divisoria
                    Rectangle()
                        .fill(Color.clear)
                        .frame(height: 1)
                        .overlay(
                            DashedDivider()
                                .stroke(Color(.systemGray3), style: StrokeStyle(lineWidth: 1, dash: [4,4]))
                        )
                        .padding(.vertical, 4)
                    
                    rowPrecio(
                        label: "Total",
                        value: totalFinal,
                        isBold: true
                    )
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6).opacity(0.5))
                )
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            
            Spacer()
            
            // Botón Continuar
            PrimaryButton("Continuar con el pago") {
                dismiss()
                onContinue(carritoId) // 🆕 CAMBIADO: Pasa el carritoId
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
    
    // MARK: - Helper row
    private func rowPrecio(
        label: String,
        value: Double,
        isBold: Bool = false,
        color: Color = .primary,
        valueText: String? = nil
    ) -> some View {
        HStack {
            Text(label)
                .font(.system(size: isBold ? 18 : 16, weight: isBold ? .semibold : .regular))
                .foregroundColor(.primary)
            
            Spacer()
            
            if let customText = valueText {
                Text(customText)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.green)
            } else {
                HStack(spacing: 4) {
                    Text("S/")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(brandPrimary)
                    Text(String(format: "%.2f", abs(value)))
                        .font(.system(size: isBold ? 18 : 16, weight: .bold))
                        .foregroundColor(color)
                }
            }
        }
    }
    
    private var brandPrimary: Color {
        Color(red: 236/255, green: 68/255, blue: 102/255)
    }
}

// Línea punteada para separar subtotal/envío del total
private struct DashedDivider: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

#Preview {
    SheetDescuento(
        subtotalOriginal: 340.0,
        shippingCost: 0.0,
        descuentoAplicado: Descuento.mock,
        carritoId: 1,
        onContinue: { carritoId in
            print("Continuar con el pago - Carrito ID: \(carritoId)")
        }
    )
}