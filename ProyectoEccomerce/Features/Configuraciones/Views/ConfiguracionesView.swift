import SwiftUI

struct ConfiguracionesView: View {
    @EnvironmentObject var coordinator: AppCoordinator
    @Environment(\.dismiss) var dismiss
    @State private var showingLogoutAlert: Bool = false

    @StateObject private var vm = LogoutViewModel()


    var body: some View {
        VStack(spacing: 0) {
            // Header decorativo
            HStack {
                Spacer()

                Text("Configuraciones")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)

                Spacer()
            }
            .padding(.vertical, 16)
            .background(Color(.systemBackground))
            .overlay(
                HStack {
                    Spacer()
                    Button {
                        // TODO: Opciones adicionales
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 18))
                            .foregroundColor(.primary)
                            .frame(width: 40, height: 40)
                    }
                    .padding(.trailing, 16)
                }
            )

            Divider()

            // Contenido scrolleable
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    // MARK: - General
                    VStack(alignment: .leading, spacing: 12) {
                        Text("General")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 16)

                        VStack(spacing: 12) {
                            SettingsRowButton(icon: "person", title: "Editar perfil") {
                                coordinator.push(.editarPerfil)
                            }

                            SettingsRowButton(icon: "lock", title: "Cambiar Contraseña") {
                                coordinator.push(.cambiarContrasena)
                            }

                            SettingsRowButton(icon: "bell", title: "Notificaciones") {
                                coordinator.push(.notificaciones)
                            }

                            SettingsRowButton(icon: "shield", title: "Seguridad") {
                                coordinator.push(.seguridad)
                            }

                            SettingsRowButton(icon: "globe", title: "Lenguaje") {
                                coordinator.push(.lenguaje)
                            }
                        }
                        .padding(.horizontal, 16)
                    }

                    // MARK: - Preferencias
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Preferencias")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 16)

                        VStack(spacing: 12) {
                            SettingsRowButton(icon: "doc.text", title: "Políticas y Aspectos legales") {
                                coordinator.push(.politicas)
                            }

                            SettingsRowButton(icon: "questionmark.circle", title: "Ayuda y Soporte") {
                                coordinator.push(.ayudaSoporte)
                            }
                        }
                        .padding(.horizontal, 16)
                    }

                    // MARK: - Cerrar sesión
                    Button {
                        showingLogoutAlert = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .font(.system(size: 18))

                            Text("Cerrar Sesión")
                                .font(.system(size: 16))
                        }
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.red.opacity(0.5), lineWidth: 1)
                        )
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
                .padding(.vertical, 24)
            }
        }
        .background(Color(.systemGroupedBackground))
        .alert("Estas seguro de cerrar sesion?", isPresented: $showingLogoutAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Cerrar sesion", role: .destructive) {
                // Ejecuta la función del ViewModel para limpiar sesión
                vm.logout()
            }
        }
        .onChange(of: vm.didLogout) { did in
            if did {
                        coordinator.selectedTab = 0
                coordinator.replace(with: .home)
            }
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        ConfiguracionesView()
            .environmentObject(AppCoordinator())
    }
}
