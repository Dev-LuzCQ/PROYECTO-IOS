import SwiftUI

struct LoginView: View {
    @EnvironmentObject var coordinator: AppCoordinator
    @StateObject private var authVM = AuthViewModel() // <-- agregado
    @State private var emailOrUsername = ""
    @State private var password = ""
    @State private var emailError: String?
    @State private var passwordError: String?
    @State private var showForgotPasswordSheet = false
    @State private var forgotPasswordFlow: ForgotPasswordFlow = .email
    @State private var recoveryEmail = ""
    
    // Dialog para mostrar errores
    @State private var showMessageDialog: Bool = false
    @State private var messageDialogText: String = ""
    @State private var messageDialogTitle: String? = nil

    enum ForgotPasswordFlow {
        case email
        case code
        case newPassword
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Correo o Nombre de usuario")
                        .font(.headline)
                    FormFieldRow(
                        iconName: "envelope",
                        text: $emailOrUsername,
                        placeholder: "example@gmail.com",
                        errorMessage: emailError
                    )
                    .onChange(of: emailOrUsername) { _, newValue in
                        validateEmail(newValue)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Contraseña")
                        .font(.headline)
                    FormFieldRow(
                        iconName: "lock",
                        text: $password,
                        placeholder: "*****",
                        isSecure: true,
                        errorMessage: passwordError
                    )
                    .onChange(of: password) { _, newValue in
                        validatePassword(newValue)
                    }
                }
                
                // Link "Olvidaste la contraseña?"
                Button {
                    forgotPasswordFlow = .email
                    showForgotPasswordSheet = true
                } label: {
                    Text("Olvidaste la contraseña?")
                        .font(.subheadline)
                        .foregroundColor(Color.brandPrimary)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, -8)

                
                                // Ejemplo dentro de LoginView
                PrimaryButton("Iniciar Sesion", isLoading: authVM.isLoading) {
                    // valida antes de llamar
                    if emailOrUsername.isEmpty || password.isEmpty { return }
                    authVM.login(username: emailOrUsername, password: password)
                }
                .padding(.top, 8)

                Text("O usa otro metodo")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                // Botón Google
                GoogleSignInButton { response in
                    authVM.loginWithGoogle(response: response)
                } onError: { error in
                    messageDialogTitle = "Error de Google Sign-In"
                    messageDialogText = error.localizedDescription
                    showMessageDialog = true
                }
                
                // Link crear cuenta
                HStack {
                    Text("¿No tienes cuenta?")
                        .foregroundColor(.secondary)
                    Button("Crear cuenta") {
                        coordinator.showCreateAccount()
                    }
                    .foregroundColor(Color.brandPrimary)
                }
                .font(.subheadline)
                .padding(.top, 8)
            }
            .padding(20)
        }
        .navigationTitle("Iniciar Sesion")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    // Acción de perfil/ayuda
                } label: {
                    Image(systemName: "person.circle")
                        .foregroundColor(.primary)
                }
            }
        }
        .sheet(isPresented: $showForgotPasswordSheet) {
            forgotPasswordSheetView
                .presentationDetents([.medium])
                .presentationDragIndicator(.hidden)
        }
        // se pone estos 2 OnChanche y 1 overlay después de .sheet
        
        // sólo navega cuando la autenticación sea exitosa
        .onChange(of: authVM.isAuthenticated) { isAuth in
            if isAuth {
                coordinator.push(.main)
            }
        }
        // muestra diálogo cuando el ViewModel publica un error
        .onChange(of: authVM.errorMessage) { newError in
            if let err = newError, !err.isEmpty {
                messageDialogTitle = "Error de Autenticación"
                messageDialogText = err
                showMessageDialog = true
            }
        }
        // overlay que muestra el componente personalizado
        .overlay {
            if showMessageDialog {
                MessageDialog(title: messageDialogTitle,
                              message: messageDialogText,
                              acceptTitle: "Aceptar") {
                    showMessageDialog = false
                    authVM.errorMessage = nil // opcional: limpiar error en VM
                }
            }
        }
    }
    
    @ViewBuilder
    private var forgotPasswordSheetView: some View {
        switch forgotPasswordFlow {
        case .email:
            SheetShowForgotEmail(
                onEmailSent: { email in
                    recoveryEmail = email
                    forgotPasswordFlow = .code
                }
            )
        case .code:
            SheetShowForgotCode(
                email: recoveryEmail,
                onCodeVerified: {
                    forgotPasswordFlow = .newPassword
                }
            )
        case .newPassword:
            SheetShowNewPassword(
                email: recoveryEmail,
                onPasswordChanged: {
                    showForgotPasswordSheet = false
                    forgotPasswordFlow = .email
                    recoveryEmail = ""
                }
            )
        }
    }
    
    private func validateEmail(_ value: String) {
        if !value.isEmpty && !value.contains("@") && !value.contains(" ") {
            emailError = nil
        } else if !value.isEmpty && !value.contains("@") {
            emailError = "Ingresa un correo o nombre de usuario válido"
        } else {
            emailError = nil
        }
    }
    
    private func validatePassword(_ value: String) {
        passwordError = nil
    }
}

#Preview {
    NavigationStack {
        LoginView()
            .environmentObject(AppCoordinator())
    }
}