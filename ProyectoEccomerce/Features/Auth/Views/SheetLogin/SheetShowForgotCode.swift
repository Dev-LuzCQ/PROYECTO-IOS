import SwiftUI

struct SheetShowForgotCode: View {
    @State private var code: [String] = ["", "", "", "", ""]
    @FocusState private var focusedField: Int?
    @State private var isVerifying = false
    @State private var showError = false
    
    let email: String
    let onCodeVerified: () -> Void
    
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
            Text("Ingresa el codigo que te enviamos")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            // Campos de código (5 dígitos)
            HStack(spacing: 12) {
                ForEach(0..<5, id: \.self) { index in
                    ForgotCodeInputField(
                        text: $code[index],
                        index: index,
                        focusedField: $focusedField,
                        isError: showError
                    )
                }
            }
            .padding(.horizontal, 32)
            .padding(.top, 24)
            
            Spacer()
            
            // Botón Verificar
            Button {
                Task {
                    await verifyCode()
                }
            } label: {
                if isVerifying {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Verificar")
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                (isVerifying || !isCodeComplete) ?
                Color.brandPrimary.opacity(0.5) : Color.brandPrimary
            )
            .cornerRadius(16)
            .disabled(isVerifying || !isCodeComplete)
            .padding(.horizontal, 32)
            .padding(.bottom, 32)
        }
        .onAppear {
            focusedField = 0
        }
    }
    
    // MARK: - Computed Properties
    private var isCodeComplete: Bool {
        code.allSatisfy { !$0.isEmpty }
    }
    
    // MARK: - Methods
    @MainActor
    private func verifyCode() async {
        guard isCodeComplete else { return }
        
        isVerifying = true
        showError = false
        
        // Simular delay de red
        try? await Task.sleep(nanoseconds: 1_500_000_000)
        
        // TODO: Validar código con backend
        
        isVerifying = false
        
        // Llamar al callback para cambiar al siguiente paso
        onCodeVerified()
    }
}

// MARK: - ForgotCodeInputField
struct ForgotCodeInputField: View {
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
                focusedField = nil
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

// MARK: - Preview
#Preview {
    SheetShowForgotCode(email: "example@gmail.com", onCodeVerified: {})
        .presentationDetents([.medium])
}