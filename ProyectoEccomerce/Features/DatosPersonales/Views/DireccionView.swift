import SwiftUI
import Foundation

struct DireccionView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: DatosPersonalesViewModel
    @EnvironmentObject var coordinator: AppCoordinator
    
    let carritoId: Int
    var onContinue: (() -> Void)?

    @State private var selectedDepartamento: Departamento?
    @State private var selectedProvincia: Provincia?
    @State private var selectedDistrito: Distrito?

    @State private var showDepartamentoPicker = false
    @State private var showProvinciaPicker = false
    @State private var showDistritoPicker = false

    private var availableProvincias: [Provincia] {
        guard let deptoId = selectedDepartamento?.id else { return [] }
        return LocationDataProvider.provincias(forDepartamento: deptoId)
    }

    private var availableDistritos: [Distrito] {
        guard let provId = selectedProvincia?.id else { return [] }
        return LocationDataProvider.distritos(forProvincia: provId)
    }

    var body: some View {
        VStack(spacing: 0) {
            scrollContent
            continueButtonView
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("Datos de Entrega")
        .toolbar { toolbarContent }
        .toolbarBackground(Color(.systemBackground), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .background(Color(.systemBackground))
        .overlay {
            if viewModel.isLoading {
                LoadingOverlay()
            }
        }
        .alert("Error", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .sheet(isPresented: $showDepartamentoPicker) { departamentoPicker }
        .sheet(isPresented: $showProvinciaPicker) { provinciaPicker }
        .sheet(isPresented: $showDistritoPicker) { distritoPicker }
    }
    
    private var scrollContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                descripcionView
                departamentoField
                provinciaField
                distritoField
                calleField
                detalleField
                checkboxGuardarDatos
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 140)
        }
    }
    
    private var descripcionView: some View {
        Text("Por favor, completa la dirección de envío para tu pedido.")
            .font(.system(size: 14))
            .foregroundColor(.secondary)
            .padding(.bottom, 8)
    }
    
    private var departamentoField: some View {
        Group {
            fieldLabel("Departamento")
            SelectRow(
                iconName: "mappin.and.ellipse",
                placeholder: "Seleccione departamento",
                value: selectedDepartamento?.nombre ?? "",
                onTap: { showDepartamentoPicker = true }
            )
        }
    }
    
    private var provinciaField: some View {
        Group {
            fieldLabel("Provincia")
            SelectRow(
                iconName: "mappin.and.ellipse",
                placeholder: "Seleccione Provincia",
                value: selectedProvincia?.nombre ?? "",
                isDisabled: selectedDepartamento == nil,
                onTap: {
                    if selectedDepartamento != nil {
                        showProvinciaPicker = true
                    }
                }
            )
        }
    }
    
    private var distritoField: some View {
        Group {
            fieldLabel("Distrito")
            SelectRow(
                iconName: "mappin.and.ellipse",
                placeholder: "Seleccione Distrito",
                value: selectedDistrito?.nombre ?? "",
                isDisabled: selectedProvincia == nil,
                onTap: {
                    if selectedProvincia != nil {
                        showDistritoPicker = true
                    }
                }
            )
        }
    }
    
    private var calleField: some View {
        Group {
            fieldLabel("Calle")
            FormFieldRow(
                iconName: "mappin.and.ellipse",
                text: Binding(
                    get: { viewModel.datos.calle },
                    set: { viewModel.datos.calle = String($0.prefix(100)) }
                ),
                placeholder: "Av. Principal 123"
            )
        }
    }
    
    private var detalleField: some View {
        Group {
            fieldLabel("Más detalles (Opcional)")
            TextEditor(text: Binding(
                get: { viewModel.datos.detalle },
                set: { viewModel.datos.detalle = String($0.prefix(200)) }
            ))
            .font(.system(size: 16))
            .foregroundColor(.primary)
            .frame(minHeight: 100, alignment: .topLeading)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(RoundedRectangle(cornerRadius: 8).fill(Color(.systemGray6)))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(.systemGray4), lineWidth: 1)
            )
            
            Text("\(viewModel.datos.detalle.count)/200")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
    
    private var checkboxGuardarDatos: some View {
        checkboxRow(
            isOn: Binding(
                get: { viewModel.datos.guardarData2 },
                set: { _ in viewModel.toggleCheckbox(\.guardarData2) }
            ),
            text: "Quisiera guardar mis datos para futuras compras"
        )
        .padding(.top, 8)
    }
    
    private var continueButtonView: some View {
        VStack {
            PrimaryButton("Continuar al pago") {
                // ✅ SOLO VALIDAR, NO GUARDAR NI CREAR NADA
                if validarDireccion() {
                    onContinue?()
                }
            }
            .disabled(!formularioValido)
            .opacity(formularioValido ? 1.0 : 0.5)
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
        .background(
            Color(.systemBackground)
                .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: -2)
                .ignoresSafeArea(edges: .bottom)
        )
    }
    
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
    
        
        
        ToolbarItem(placement: .navigationBarTrailing) {
            cartButton
        }
    }
    
    private var backButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.primary)
                .frame(width: 34, height: 34)
                .background(Circle().fill(Color(.systemGray6)))
        }
    }
    
    private var cartButton: some View {
        Button {
            coordinator.push(.carrito)
        } label: {
            Image(systemName: "bag")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.primary)
                .frame(width: 34, height: 34)
                .background(Circle().fill(Color(.systemGray6)))
        }
    }
    
    // MARK: - Pickers
    
    private var departamentoPicker: some View {
        PickerSheet(
            title: "Selecciona Departamento",
            items: LocationDataProvider.departamentos,
            selectedItem: $selectedDepartamento,
            displayText: { $0.nombre },
            onSelect: { newDepartamento in
                selectedDepartamento = newDepartamento
                viewModel.datos.departamento = newDepartamento.nombre
                selectedProvincia = nil
                selectedDistrito = nil
                viewModel.datos.provincia = ""
                viewModel.datos.distrito = ""
                showDepartamentoPicker = false
            }
        )
    }
    
    private var provinciaPicker: some View {
        PickerSheet(
            title: "Selecciona Provincia",
            items: availableProvincias,
            selectedItem: $selectedProvincia,
            displayText: { $0.nombre },
            onSelect: { newProvincia in
                selectedProvincia = newProvincia
                viewModel.datos.provincia = newProvincia.nombre
                selectedDistrito = nil
                viewModel.datos.distrito = ""
                showProvinciaPicker = false
            }
        )
    }
    
    private var distritoPicker: some View {
        PickerSheet(
            title: "Selecciona Distrito",
            items: availableDistritos,
            selectedItem: $selectedDistrito,
            displayText: { $0.nombre },
            onSelect: { newDistrito in
                selectedDistrito = newDistrito
                viewModel.datos.distrito = newDistrito.nombre
                showDistritoPicker = false
            }
        )
    }
    
    // MARK: - Validation
    
    private var formularioValido: Bool {
        !viewModel.datos.departamento.isEmpty &&
        !viewModel.datos.provincia.isEmpty &&
        !viewModel.datos.distrito.isEmpty &&
        !viewModel.datos.calle.isEmpty
    }
    
    private func validarDireccion() -> Bool {
        var esValido = true
        
        if viewModel.datos.departamento.isEmpty {
            viewModel.errorMessage = "Por favor selecciona un departamento"
            esValido = false
        } else if viewModel.datos.provincia.isEmpty {
            viewModel.errorMessage = "Por favor selecciona una provincia"
            esValido = false
        } else if viewModel.datos.distrito.isEmpty {
            viewModel.errorMessage = "Por favor selecciona un distrito"
            esValido = false
        } else if viewModel.datos.calle.isEmpty {
            viewModel.errorMessage = "Por favor ingresa la calle"
            esValido = false
        }
        
        return esValido
    }
    
    // MARK: - Helper Components
    
    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.primary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func checkboxRow(isOn: Binding<Bool>, text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Button { isOn.wrappedValue.toggle() } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.primary, lineWidth: 1)
                        .frame(width: 20, height: 20)
                    if isOn.wrappedValue {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 20, height: 20)
                            .background(RoundedRectangle(cornerRadius: 4).fill(brandPrimary))
                    }
                }
            }
            .buttonStyle(.plain)
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    
    private var brandPrimary: Color {
        Color(red: 236/255, green: 68/255, blue: 102/255)
    }
}

// MARK: - Select Row Component
private struct SelectRow: View {
    let iconName: String
    let placeholder: String
    let value: String
    var isDisabled: Bool = false
    let onTap: () -> Void

    var body: some View {
        Button { onTap() } label: {
            HStack(spacing: 12) {
                Image(systemName: iconName)
                    .foregroundColor(isDisabled ? Color(.systemGray3) : (value.isEmpty ? .gray : .primary))
                    .frame(width: 28, height: 28)
                Text(value.isEmpty ? placeholder : value)
                    .foregroundColor(isDisabled ? Color(.systemGray3) : (value.isEmpty ? Color(.placeholderText) : .primary))
                    .font(.system(size: 16))
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.down")
                    .foregroundColor(isDisabled ? Color(.systemGray3) : .gray)
                    .font(.system(size: 14, weight: .semibold))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(RoundedRectangle(cornerRadius: 8).fill(isDisabled ? Color(.systemGray5) : Color(.systemGray6)))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isDisabled ? Color(.systemGray4) : Color(.systemGray4), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
    }
}

// MARK: - Picker Sheet Component
private struct PickerSheet<T: Identifiable & Hashable>: View {
    let title: String
    let items: [T]
    @Binding var selectedItem: T?
    let displayText: (T) -> String
    let onSelect: (T) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(items) { item in
                    Button { onSelect(item) } label: {
                        HStack {
                            Text(displayText(item))
                                .foregroundColor(.primary)
                            Spacer()
                            if selectedItem?.id == item.id {
                                Image(systemName: "checkmark")
                                    .foregroundColor(Color(red: 236/255, green: 68/255, blue: 102/255))
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                            .font(.system(size: 24))
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    NavigationStack {
        DireccionView(
            viewModel: DatosPersonalesViewModel(),
            carritoId: 1
        )
        .environmentObject(AppCoordinator())
    }
}