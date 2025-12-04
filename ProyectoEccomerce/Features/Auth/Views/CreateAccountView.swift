import SwiftUI

struct CreateAccountView: View {
    @EnvironmentObject var coordinator: AppCoordinator
    @StateObject private var authVM = AuthViewModel()

    @State private var nombre = ""
    @State private var email = ""
    @State private var password = ""
    @State private var passwordConfirm = ""
    @State private var nombreError: String?
    @State private var emailError: String?
    @State private var passwordError: String?
    @State private var passwordConfirmError: String?
    @State private var showMessageDialog: Bool = false
    @State private var messageDialogText: String = ""
    @State private var messageDialogTitle: String? = nil



    private var isFormValid: Bool {
        return nombreError == nil &&
               emailError == nil &&
               passwordError == nil &&
               passwordConfirmError == nil &&
               !nombre.isEmpty &&
               !email.isEmpty &&
               !password.isEmpty &&
               !passwordConfirm.isEmpty
    }   
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Nombre de usuario")
                        .font(.headline)
                    FormFieldRow(
                        iconName: "person",
                        text: $nombre,
                        placeholder: "Jhon Doe",
                        errorMessage: nombreError
                    )
                    .onChange(of: nombre) { _, newValue in
                        validateNombre(newValue)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Correo Electronico")
                        .font(.headline)
                    FormFieldRow(
                        iconName: "envelope",
                        text: $email,
                        placeholder: "example@gmail.com",
                        errorMessage: emailError
                    )
                    .onChange(of: email) { _, newValue in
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

                VStack(alignment: .leading, spacing: 8) {
                    Text("Confirmar Contraseña")
                        .font(.headline)
                    FormFieldRow(
                        iconName: "lock",
                        text: $passwordConfirm,
                        placeholder: "*****",
                        isSecure: true,
                        errorMessage: passwordConfirmError
                    )
                    .onChange(of: passwordConfirm) { _, newValue in
                        validatePasswordConfirm(newValue)
                    }
                }
                
                PrimaryButton("Crear una cuenta") {
                    if isFormValid {
                        // Navegar a la vista de verificación
                        coordinator.push(.verification(email: email, nombre: nombre, password: password))
                    }
                }
                .padding(.top, 8)

                Text("O usa otro metodo")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                GoogleSignInButton { response in
                    authVM.loginWithGoogle(response: response)
                } onError: { error in
                    messageDialogTitle = "Error de Google Sign-In"
                    messageDialogText = error.localizedDescription
                    showMessageDialog = true
                }
                
                // Link iniciar sesión
                HStack {
                    Text("¿Ya tienes cuenta?")
                        .foregroundColor(.secondary)
                    Button("Iniciar sesión") {
                        coordinator.pop() // Volver al login
                    }
                    .foregroundColor(Color(red: 236/255, green: 68/255, blue: 102/255))
                }
                .font(.subheadline)
                .padding(.top, 8)
            }
            .padding(20)
        }
        .navigationTitle("Crear Cuenta")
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
        .onChange(of: authVM.isAuthenticated) { isAuth in
            if isAuth {
                coordinator.push(.main)
            }
        }
        .overlay {
            if showMessageDialog {
                MessageDialog(title: messageDialogTitle,
                              message: messageDialogText,
                              acceptTitle: "Aceptar") {
                    showMessageDialog = false
                }
            }
        }

    }
    
    // Validaciones
    private func validateNombre(_ value: String) {
        if !value.isEmpty && value.rangeOfCharacter(from: .decimalDigits) != nil {
            nombreError = "No tiene que haber numeros"
        } else {
            nombreError = nil
        }
    }
    
    private func validateEmail(_ value: String) {
        if !value.isEmpty && !value.contains("@") {
            emailError = "Tiene que poner un correo valido"
        } else {
            emailError = nil
        }
    }
    
    private func validatePassword(_ value: String) {
        passwordError = nil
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
}

// #Preview {
//     NavigationStack {
//         CreateAccountView()
//             .environmentObject(AppCoordinator())
//     }
// }
