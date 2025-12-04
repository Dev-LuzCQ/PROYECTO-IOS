import SwiftUI

struct CambiarContrasenaView: View {
    @Environment(\.dismiss) var dismiss
    @State private var contrasena: String = ""
    @State private var confirmarContrasena: String = ""
    @State private var showContrasena: Bool = false
    @State private var showConfirmarContrasena: Bool = false
    @State private var showingSuccessAlert: Bool = false
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header Text
                VStack(alignment: .leading, spacing: 8) {
                    Text("Cambiar Contraseña")
                        .font(.system(size: 24, weight: .bold))

                    Text("Ingresa tu nueva contraseña")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.top, 24)

                // Form Fields
                VStack(spacing: 24) {
                    // Contraseña
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Contraseña")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)

                        HStack(spacing: 12) {
                            Image(systemName: "lock")
                                .font(.system(size: 18))
                                .foregroundColor(.gray)
                                .frame(width: 24)

                            if showContrasena {
                                TextField("••••••", text: $contrasena)
                                    .font(.system(size: 16))
                            } else {
                                SecureField("••••••", text: $contrasena)
                                    .font(.system(size: 16))
                            }

                            Button {
                                showContrasena.toggle()
                            } label: {
                                Image(systemName: showContrasena ? "eye.slash" : "eye")
                                    .font(.system(size: 18))
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }

                    // Confirmar Contraseña
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Confirmar Contraseña")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)

                        HStack(spacing: 12) {
                            Image(systemName: "lock")
                                .font(.system(size: 18))
                                .foregroundColor(.gray)
                                .frame(width: 24)

                            if showConfirmarContrasena {
                                TextField("••••••", text: $confirmarContrasena)
                                    .font(.system(size: 16))
                            } else {
                                SecureField("••••••", text: $confirmarContrasena)
                                    .font(.system(size: 16))
                            }

                            Button {
                                showConfirmarContrasena.toggle()
                            } label: {
                                Image(systemName: showConfirmarContrasena ? "eye.slash" : "eye")
                                    .font(.system(size: 18))
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }

                    // Error Message
                    if let errorMessage {
                        Text(errorMessage)
                            .font(.system(size: 14))
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(.horizontal, 16)

                // Cambiar ahora Button
                Button {
                    cambiarContrasena()
                } label: {
                    Text("Cambiar ahora")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(isFormValid ? Color.brandPrimary : Color.gray.opacity(0.3))
                        .cornerRadius(25)
                }
                .disabled(!isFormValid)
                .padding(.horizontal, 16)
                .padding(.top, 8)

                Spacer()
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Cambiar Contraseña")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            

            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    // TODO: Handle additional settings
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .foregroundColor(.primary)
                }
            }
        }
        .alert("Contraseña Actualizada", isPresented: $showingSuccessAlert) {
            Button("OK") {
                dismiss()
            }
        } message: {
            Text("Tu contraseña ha sido cambiada exitosamente")
        }
    }

    private var isFormValid: Bool {
        !contrasena.isEmpty &&
        !confirmarContrasena.isEmpty &&
        contrasena.count >= 6 &&
        contrasena == confirmarContrasena
    }

    private func cambiarContrasena() {
        // Validate passwords match
        guard contrasena == confirmarContrasena else {
            errorMessage = "Las contraseñas no coinciden"
            return
        }

        // Validate password length
        guard contrasena.count >= 6 else {
            errorMessage = "La contraseña debe tener al menos 6 caracteres"
            return
        }

        // TODO: Implement password change API call
        errorMessage = nil
        showingSuccessAlert = true
    }
}

#Preview {
    NavigationStack {
        CambiarContrasenaView()
    }
}
