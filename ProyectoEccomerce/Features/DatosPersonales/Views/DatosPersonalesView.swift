import SwiftUI
import Foundation

struct DatosPersonalesView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var viewModel: DatosPersonalesViewModel
    @EnvironmentObject var coordinator: AppCoordinator
    @State private var deseaFactura: Bool = false
    @State private var novedades: Bool = false

    let carritoId: Int
    var onContinue: (() -> Void)?
    
    var body: some View {
        VStack(spacing: 0) {
            scrollContent
            continueButtonView
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("Datos Personales")
        .toolbar {
            toolbarContent
        }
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
            Button("OK") {
                viewModel.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .task {
            await viewModel.cargarDatosGuardados()
        }
    }
    
    // MARK: - View Components
    
    private var scrollContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                descripcionView
                formularioView
                checkboxesView
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 140)
        }
    }
    
    private var descripcionView: some View {
        Text("Solicitamos únicamente la información esencial para la finalización de la compra.")
            .font(.system(size: 14))
            .foregroundColor(.secondary)
            .padding(.bottom, 8)
    }
    
    private var formularioView: some View {
        VStack(alignment: .leading, spacing: 20) {
            correoField
            nombreField
            apellidosField
            documentoField
            telefonoField
        }
    }
    
    private var correoField: some View {
        Group {
            fieldLabel("Correo electrónico")
            FormFieldRow(
                iconName: "envelope",
                text: Binding(
                    get: { viewModel.datos.correo },
                    set: { viewModel.actualizarCorreo($0) }
                ),
                placeholder: "example@gmail.com",
                errorMessage: viewModel.mostrarErrorCorreo ? "Ingresa un correo válido" : nil
            )
        }
    }
    
    private var nombreField: some View {
        Group {
            fieldLabel("Nombre")
            FormFieldRow(
                iconName: "person",
                text: Binding(
                    get: { viewModel.datos.nombre },
                    set: { viewModel.actualizarNombre($0) }
                ),
                placeholder: "Jhon"
            )
        }
    }
    
    private var apellidosField: some View {
        Group {
            fieldLabel("Apellidos")
            FormFieldRow(
                iconName: "person",
                text: Binding(
                    get: { viewModel.datos.apellidos },
                    set: { viewModel.actualizarApellidos($0) }
                ),
                placeholder: "Doe"
            )
        }
    }
    
    private var documentoField: some View {
        Group {
            fieldLabel("Documento de Identidad")
            FormFieldRow(
                iconName: "creditcard",
                text: Binding(
                    get: { viewModel.datos.documento },
                    set: { viewModel.actualizarDocumento($0) }
                ),
                placeholder: "12345678",
                errorMessage: viewModel.mostrarErrorDocumento ? "El documento debe tener 8 dígitos" : nil
            )
        }
    }
    
    private var telefonoField: some View {
        Group {
            fieldLabel("Teléfono / Móvil")
            FormFieldRow(
                iconName: "phone",
                text: Binding(
                    get: { viewModel.datos.telefono },
                    set: { viewModel.actualizarTelefono($0) }
                ),
                placeholder: "900 818 835",
                errorMessage: viewModel.mostrarErrorTelefono ? "El teléfono debe tener 9 dígitos" : nil
            )
        }
    }
    
    private var checkboxesView: some View {
        VStack(alignment: .leading, spacing: 16) {
            checkboxGuardarDatos
            checkboxFactura
            checkboxNovedades
            checkboxTerminos
            
            if viewModel.mostrarErrorAcepta {
                errorText("Debes aceptar los términos y condiciones")
            }
        }
        .padding(.top, 8)
    }
    
    private var checkboxGuardarDatos: some View {
        checkboxRow(
            isOn: Binding(
                get: { viewModel.datos.guardarData1 },
                set: { _ in viewModel.toggleCheckbox(\.guardarData1) }
            ),
            text: "Quisiera guardar mis datos para futuras compras"
        )
    }
    
    private var checkboxFactura: some View {
        checkboxRow(
            isOn: $deseaFactura,
            text: "Deseo Factura"
        )
    }

    private var checkboxNovedades: some View {
        checkboxRow(
            isOn: $novedades,
            text: "Quiero recibir novedades y promociones"
        )
    }
    
    private var checkboxTerminos: some View {
        checkboxRow(
            isOn: Binding(
                get: { viewModel.datos.acepta },
                set: { _ in viewModel.toggleCheckbox(\.acepta) }
            ),
            customLabel: {
                termsAndConditionsText
            }
        )
    }
    
    private var continueButtonView: some View {
        VStack {
            PrimaryButton("Continuar con dirección") {
                // ✅ SOLO VALIDAR, NO CREAR NADA
                if validarCamposBasicos() {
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
    
    // MARK: - Validation
    
    private var formularioValido: Bool {
        !viewModel.datos.nombre.isEmpty &&
        !viewModel.datos.apellidos.isEmpty &&
        !viewModel.datos.documento.isEmpty &&
        !viewModel.datos.telefono.isEmpty &&
        !viewModel.datos.correo.isEmpty &&
        viewModel.datos.esCorreoValido &&
        viewModel.datos.esDocumentoValido &&
        viewModel.datos.esTelefonoValido &&
        viewModel.datos.acepta
    }
    
    private func validarCamposBasicos() -> Bool {
        // Limpiar errores previos
        viewModel.mostrarErrorCorreo = false
        viewModel.mostrarErrorNombre = false
        viewModel.mostrarErrorApellidos = false
        viewModel.mostrarErrorDocumento = false
        viewModel.mostrarErrorTelefono = false
        viewModel.mostrarErrorAcepta = false
        
        var esValido = true
        
        // Validar campos vacíos
        if viewModel.datos.nombre.isEmpty {
            viewModel.mostrarErrorNombre = true
            esValido = false
        }
        
        if viewModel.datos.apellidos.isEmpty {
            viewModel.mostrarErrorApellidos = true
            esValido = false
        }
        
        if viewModel.datos.documento.isEmpty || !viewModel.datos.esDocumentoValido {
            viewModel.mostrarErrorDocumento = true
            esValido = false
        }
        
        if viewModel.datos.telefono.isEmpty || !viewModel.datos.esTelefonoValido {
            viewModel.mostrarErrorTelefono = true
            esValido = false
        }
        
        if viewModel.datos.correo.isEmpty || !viewModel.datos.esCorreoValido {
            viewModel.mostrarErrorCorreo = true
            esValido = false
        }
        
        if !viewModel.datos.acepta {
            viewModel.mostrarErrorAcepta = true
            esValido = false
        }
        
        if !esValido {
            viewModel.errorMessage = "Por favor completa todos los campos correctamente"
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
    
    private func errorText(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12))
            .foregroundColor(.red)
            .padding(.leading, 40)
            .padding(.top, -12)
    }
    
    private func checkboxRow(isOn: Binding<Bool>, text: String) -> some View {
        checkboxRow(isOn: isOn) {
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(.primary)
                .multilineTextAlignment(.leading)
        }
    }
    
    private func checkboxRow<Label: View>(isOn: Binding<Bool>, @ViewBuilder customLabel: () -> Label) -> some View {
        HStack(alignment: .top, spacing: 8) {
            checkboxButton(isOn: isOn)
            customLabel()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    
    private func checkboxButton(isOn: Binding<Bool>) -> some View {
        Button {
            isOn.wrappedValue.toggle()
        } label: {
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
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }
            }
        }
        .buttonStyle(.plain)
    }
    
    private var termsAndConditionsText: some View {
        (
            Text("Acepto los ")
                .foregroundColor(.primary)
            +
            Text("Términos y Condiciones")
                .foregroundColor(brandPrimary)
                .fontWeight(.semibold)
            +
            Text(" y la ")
                .foregroundColor(.primary)
            +
            Text("Política de protección de datos personales")
                .foregroundColor(brandPrimary)
                .fontWeight(.semibold)
        )
        .font(.system(size: 14))
        .multilineTextAlignment(.leading)
    }
    
    private var brandPrimary: Color {
        Color(red: 236/255, green: 68/255, blue: 102/255)
    }
}

#Preview {
    NavigationStack {
        DatosPersonalesView(carritoId: 1)
            .environmentObject(DatosPersonalesViewModel())
            .environmentObject(AppCoordinator())
    }
}
