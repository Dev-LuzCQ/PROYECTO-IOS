import SwiftUI

struct VerificationView: View {
    @EnvironmentObject var coordinator: AppCoordinator
    @Environment(\.dismiss) var dismiss
    
    let email: String
    let nombre: String
    let password: String
    @State private var code: [String] = ["", "", "", "", ""]
    @FocusState private var focusedField: Int?
    @State private var isVerifying = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showSuccessSheet = false


    // @StateObject private var vefVM = VefSendViewModel()
    @StateObject private var vefVM = VefSendViewModel()
    // También ser propietario del CreateAccountViewModel para ejecutar createAccount aquí
    @StateObject private var createVM = CreateAccountViewModel()


    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Icono de email
                ZStack {
                    Circle()
                        .fill(Color.brandPrimary.opacity(0.1))
                        .frame(width: 180, height: 180)
                    
                    Circle()
                        .fill(Color.brandPrimary)
                        .frame(width: 120, height: 120)
                    
                    VStack(spacing: 8) {
                        Image(systemName: "envelope.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                        
                    }
                }
                .padding(.top, 40)
                
                // Título y subtítulo
                VStack(spacing: 12) {
                    Text("Codigo de verificacion")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    VStack(spacing: 4) {
                        Text("Hemos enviado un codigo de verificacion a")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text(email)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                
                // Campos de código (5 dígitos)
                HStack(spacing: 12) {
                    ForEach(0..<5, id: \.self) { index in
                        CodeInputField(
                            text: $code[index],
                            index: index,
                            focusedField: $focusedField,
                            isError: showError
                        )
                    }
                }
                .padding(.horizontal, 32)
                
                
                // Botón Verificar
                PrimaryButton("Verificar") {
                    await verifyCode()
                }
                .disabled(isVerifying || !isCodeComplete)
                .padding(.horizontal, 32)
                .padding(.top, 8)
                
                // Link reenviar código
                HStack(spacing: 4) {
                    Text("No recibiste un codigo?")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Button("Reenvia") {
                        Task {
                            await resendCode()
                        }
                    }
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.brandPrimary)
                    .disabled(isVerifying)
                }
                .padding(.top, 8)
                
                Spacer()
            }
        }
        .navigationTitle("Verficacion")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(false)
        .onAppear {
            Task {
                focusedField = 0 // Auto-focus en el primer campo
                vefVM.email = email
                await vefVM.sendCode()
                if !vefVM.didSendCode, let msg = vefVM.message {
                    showError = true
                    errorMessage = msg
                }
            }
        }
        .sheet(isPresented: $showSuccessSheet) {
            SheetVerifySuccess()
                .presentationDetents([.medium])
                .presentationDragIndicator(.hidden)
        }
         .onChange(of: vefVM.didVerify) { didVerify in
            print("[VerificationView] onChange didVerify:", didVerify)
            guard didVerify else { return }
            Task { @MainActor in
                print("[VerificationView] starting create account with nombre:\(nombre) email:\(email)")
                createVM.nombre = nombre
                createVM.email = email
                createVM.password = password
                createVM.passwordConfirm = password   // <- importante

                await createVM.createAccount()

                print("[VerificationView] createAccount finished didCreateAccount:\(createVM.didCreateAccount) apiError:\(String(describing: createVM.apiError))")
                if createVM.didCreateAccount {
                    // mostrar sheet de éxito; la navegación se hará al cerrar el sheet
                    showSuccessSheet = true
                } else if let msg = createVM.apiError {
                    showError = true
                    errorMessage = msg
                } else {
                    showError = true
                    errorMessage = "Error desconocido al crear la cuenta"
                }
            }
        }
        .overlay{
            // Mensaje de error
                if showError {
                MessageDialog(
                    title: "Error",
                    message: errorMessage,
                    acceptTitle: "Aceptar"
                ) {
                    // dismiss
                    showError = false
                }
                .transition(.opacity)
                .zIndex(10)
            }
        }
    }
    
    // MARK: - Computed Properties
    private var isCodeComplete: Bool {
        code.allSatisfy { !$0.isEmpty }
    }
    
    private var verificationCode: String {
        code.joined()
    }
    
    // MARK: - Methods
    @MainActor
    private func verifyCode() async {
        guard isCodeComplete else { return }
                    isVerifying = true
                    showError = false

                    // preparar vefVM y llamar a la api
                    vefVM.email = email
                    vefVM.code = verificationCode
                    await vefVM.verifyCode()
                    
                    if !vefVM.didVerify {
            let msg = vefVM.message ?? "Código no coincide. Por favor verifica e intenta nuevamente."
            showError = true
            errorMessage = msg
        }

                    
                    isVerifying = false
    }
    
    private func resendCode() async {
        isVerifying = true
        showError = false
                            
        vefVM.email = email
                            // generar y enviar código desde vefVM (el vefVM genera el código internamente)
        await vefVM.sendCode()
                            
        if vefVM.didSendCode {
            code = ["", "", "", "", ""]
            focusedField = 0
        } else if let msg = vefVM.message {
            showError = true
            errorMessage = msg
        }
        isVerifying = false
    }
    
}

// MARK: - CodeInputField
struct CodeInputField: View {
    @Binding var text: String
    let index: Int
    @FocusState.Binding var focusedField: Int?
    let isError: Bool
    
    var body: some View {
        TextField("", text: $text)
            .keyboardType(.numberPad)
            .multilineTextAlignment(.center)
            .font(.system(size: 32, weight: .bold))
            .frame(width: 60, height: 70)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(borderColor, lineWidth: 2)
            )
            .focused($focusedField, equals: index)
            .onChange(of: text) { oldValue, newValue in
                handleTextChange(oldValue: oldValue, newValue: newValue)
            }
    }
    
    private var borderColor: Color {
        if isError {
            return .red
        } else if focusedField == index {
            return Color.brandPrimary
        } else if !text.isEmpty {
            return Color.brandPrimary
        } else {
            return .clear
        }
    }
    
    private func handleTextChange(oldValue: String, newValue: String) {
        // Limitar a un solo dígito
        if newValue.count > 1 {
            text = String(newValue.suffix(1))
        }
        
        // Solo permitir números
        let filtered = text.filter { $0.isNumber }
        if filtered != text {
            text = filtered
        }
        
        // Auto-avanzar al siguiente campo
        if !text.isEmpty && text.count == 1 {
            if index < 4 {
                focusedField = index + 1
            } else {
                focusedField = nil // Ocultar teclado en el último campo
            }
        }
        
        // Retroceder al campo anterior si se borra
        if text.isEmpty && oldValue.count == 1 {
            if index > 0 {
                focusedField = index - 1
            }
        }
    }
}
