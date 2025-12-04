import SwiftUI

struct SheetShowForgotEmail: View {
    @State private var email = ""
    @State private var emailError: String?
    @State private var isSending = false
    @FocusState private var isEmailFocused: Bool
    
    let onEmailSent: (String) -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            // Indicador visual del sheet
            Capsule()
                .fill(Color(.systemGray4))
                .frame(width: 40, height: 5)
                .padding(.top, 12)
            
            // Título
            Text("Olvidaste la contraseña")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.top, 16)
            
            // Subtítulo
            Text("Puedes recuperar tu cuenta con tu correo")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            // Campo de correo
            VStack(alignment: .leading, spacing: 8) {
                Text("Correo electronico")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                HStack(spacing: 12) {
                    Image(systemName: "envelope.fill")
                        .foregroundColor(.secondary)
                        .frame(width: 24)
                    
                    TextField("example@gmail.com", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                        .focused($isEmailFocused)
                        .onChange(of: email) { _, newValue in
                            validateEmail(newValue)
                        }
                    
                    if !email.isEmpty && emailError == nil {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(emailError != nil ? Color.red : Color.clear, lineWidth: 1)
                )
                
                if let error = emailError {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
            .padding(.horizontal, 32)
            .padding(.top, 16)
            
            Spacer()
            
            // Botón Enviar código
            Button {
                Task {
                    await sendRecoveryCode()
                }
            } label: {
                if isSending {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Enviar codigo")
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                (isSending || email.isEmpty || emailError != nil) ?
                Color.brandPrimary.opacity(0.5) : Color.brandPrimary
            )
            .cornerRadius(16)
            .disabled(isSending || email.isEmpty || emailError != nil)
            .padding(.horizontal, 32)
            .padding(.bottom, 32)
        }
    }
    
    // MARK: - Methods
    private func validateEmail(_ value: String) {
        if !value.isEmpty {
            let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
            let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
            
            if !emailPredicate.evaluate(with: value) {
                emailError = "Correo electrónico inválido"
            } else {
                emailError = nil
            }
        } else {
            emailError = nil
        }
    }
    
    @MainActor
    private func sendRecoveryCode() async {
        guard !email.isEmpty && emailError == nil else { return }
        
        isSending = true
        
        // Simular envío de código
        try? await Task.sleep(nanoseconds: 1_500_000_000)
        
        // TODO: Aquí iría la llamada al backend para enviar el código
        
        isSending = false
        
        // Llamar al callback para cambiar al siguiente paso
        onEmailSent(email)
    }
}

// MARK: - Preview
#Preview {
    SheetShowForgotEmail(onEmailSent: { _ in })
        .presentationDetents([.medium])
}