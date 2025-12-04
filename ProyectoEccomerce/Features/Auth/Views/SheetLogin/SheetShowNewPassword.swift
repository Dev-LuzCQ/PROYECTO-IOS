import SwiftUI

struct SheetShowNewPassword: View {
    @EnvironmentObject var coordinator: AppCoordinator
    
    @State private var password = ""
    @State private var passwordConfirm = ""
    @State private var showPassword = false
    @State private var showPasswordConfirm = false
    @State private var passwordError: String?
    @State private var passwordConfirmError: String?
    @State private var isChanging = false
    @State private var showSuccessSheet = false
    @FocusState private var focusedField: Field?
    
    let email: String
    let onPasswordChanged: () -> Void
    
    enum Field {
        case password, passwordConfirm
    }
    
    var body: some View {
        VStack(spacing: 24) {
            // Indicador visual del sheet
            Capsule()
                .fill(Color(.systemGray4))
                .frame(width: 40, height: 5)
                .padding(.top, 12)
            
            // Título
            Text("Crea tu nueva contraseña")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.top, 16)
            
            // Subtítulo
            Text("Ingresa el codigo que te enviamos")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            // Campo de contraseña
            VStack(alignment: .leading, spacing: 8) {
                Text("Contraseña")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                HStack(spacing: 12) {
                    Image(systemName: "lock.fill")
                        .foregroundColor(.secondary)
                        .frame(width: 24)
                    
                    if showPassword {
                        TextField("", text: $password)
                            .focused($focusedField, equals: .password)
                            .onChange(of: password) { _, newValue in
                                validatePassword(newValue)
                            }
                    } else {
                        SecureField("", text: $password)
                            .focused($focusedField, equals: .password)
                            .onChange(of: password) { _, newValue in
                                validatePassword(newValue)
                            }
                    }
                    
                    Button(action: { showPassword.toggle() }) {
                        Image(systemName: showPassword ? "eye.fill" : "eye.slash.fill")
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(passwordError != nil ? Color.red : Color.clear, lineWidth: 1)
                )
                
                if let error = passwordError {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
            .padding(.horizontal, 32)
            .padding(.top, 16)
            
            // Campo de confirmar contraseña
            VStack(alignment: .leading, spacing: 8) {
                Text("Confirmar Contraseña")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                HStack(spacing: 12) {
                    Image(systemName: "lock.fill")
                        .foregroundColor(.secondary)
                        .frame(width: 24)
                    
                    if showPasswordConfirm {
                        TextField("", text: $passwordConfirm)
                            .focused($focusedField, equals: .passwordConfirm)
                            .onChange(of: passwordConfirm) { _, newValue in
                                validatePasswordConfirm(newValue)
                            }
                    } else {
                        SecureField("", text: $passwordConfirm)
                            .focused($focusedField, equals: .passwordConfirm)
                            .onChange(of: passwordConfirm) { _, newValue in
                                validatePasswordConfirm(newValue)
                            }
                    }
                    
                    Button(action: { showPasswordConfirm.toggle() }) {
                        Image(systemName: showPasswordConfirm ? "eye.fill" : "eye.slash.fill")
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(passwordConfirmError != nil ? Color.red : Color.clear, lineWidth: 1)
                )
                
                if let error = passwordConfirmError {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
            .padding(.horizontal, 32)
            
            Spacer()
            
            // Botón Cambiar contraseña
            Button {
                Task {
                    await changePassword()
                }
            } label: {
                if isChanging {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Cambiar contraseña")
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                (isChanging || !isFormValid) ?
                Color.brandPrimary.opacity(0.5) : Color.brandPrimary
            )
            .cornerRadius(16)
            .disabled(isChanging || !isFormValid)
            .padding(.horizontal, 32)
            .padding(.bottom, 32)
        }
        .sheet(isPresented: $showSuccessSheet, onDismiss: {
            // Cuando se cierre el sheet de éxito, cerrar también este
            onPasswordChanged()
        }) {
            SheetNewPasswordSuccess()
                .presentationDetents([.medium])
                .presentationDragIndicator(.hidden)
        }
    }
    
    // MARK: - Computed Properties
    private var isFormValid: Bool {
        return !password.isEmpty &&
               !passwordConfirm.isEmpty &&
               passwordError == nil &&
               passwordConfirmError == nil
    }
    
    // MARK: - Methods
    private func validatePassword(_ value: String) {
        if !value.isEmpty && value.count < 6 {
            passwordError = "La contraseña debe tener al menos 6 caracteres"
        } else {
            passwordError = nil
        }
        
        // Re-validar confirmación si ya tiene contenido
        if !passwordConfirm.isEmpty {
            validatePasswordConfirm(passwordConfirm)
        }
    }
    
    private func validatePasswordConfirm(_ value: String) {
        if !value.isEmpty && value != password {
            passwordConfirmError = "Las contraseñas no coinciden"
        } else {
            passwordConfirmError = nil
        }
    }
    
    @MainActor
    private func changePassword() async {
        guard isFormValid else { return }
        
        isChanging = true
        
        // Simular cambio de contraseña
        try? await Task.sleep(nanoseconds: 1_500_000_000)
        
        // TODO: Aquí iría la llamada al backend para cambiar la contraseña
        
        isChanging = false
        
        // Mostrar sheet de éxito
        showSuccessSheet = true
    }
}

// MARK: - Preview
#Preview {
    SheetShowNewPassword(email: "example@gmail.com", onPasswordChanged: {})
        .environmentObject(AppCoordinator())
        .presentationDetents([.medium])
}