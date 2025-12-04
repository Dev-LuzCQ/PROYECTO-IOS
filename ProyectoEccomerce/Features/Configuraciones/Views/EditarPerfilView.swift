import SwiftUI
import PhotosUI

struct EditarPerfilView: View {
    @Environment(\.dismiss) var dismiss
    @State private var nombreUsuario: String = "Alexander"
    @State private var correoElectronico: String = "alexander@gmail.com"
    @State private var isGoogleConnected: Bool = true
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var profileImage: Image?
    @State private var showingDesconectarAlert: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Profile Image Section
                VStack(spacing: 16) {
                    ZStack(alignment: .bottomTrailing) {
                        if let profileImage {
                            profileImage
                                .resizable()
                                .scaledToFill()
                                .frame(width: 120, height: 120)
                                .clipShape(Circle())
                        } else {
                            Circle()
                                .fill(Color(.systemGray5))
                                .frame(width: 120, height: 120)
                                .overlay(
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 50))
                                        .foregroundColor(.gray)
                                )
                        }

                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                            ZStack {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 36, height: 36)
                                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)

                                Image(systemName: "camera.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(.black)
                            }
                        }
                        .offset(x: -4, y: -4)
                    }
                }
                .padding(.top, 24)

                // Form Fields
                VStack(spacing: 24) {
                    // Nombre de usuario
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Nombre de usuario")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)

                        HStack(spacing: 12) {
                            Image(systemName: "person")
                                .font(.system(size: 18))
                                .foregroundColor(.gray)
                                .frame(width: 24)

                            TextField("Nombre de usuario", text: $nombreUsuario)
                                .font(.system(size: 16))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }

                    // Correo Electrónico
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Correo Electronico")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)

                        HStack(spacing: 12) {
                            Image(systemName: "envelope")
                                .font(.system(size: 18))
                                .foregroundColor(.gray)
                                .frame(width: 24)

                            TextField("Correo electrónico", text: $correoElectronico)
                                .font(.system(size: 16))
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }

                    // Cuenta conectada con Google
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Cuenta conectada con")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)

                        HStack(spacing: 12) {
                            Image("google")
                                .resizable()
                                .frame(width: 24, height: 24)

                            Text("Google")
                                .font(.system(size: 16))
                                .foregroundColor(.primary)

                            Spacer()

                            Image(systemName: "link")
                                .font(.system(size: 18))
                                .foregroundColor(.gray)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)

                        if isGoogleConnected {
                            Button {
                                showingDesconectarAlert = true
                            } label: {
                                HStack(spacing: 8) {
                                    Text("Desvincular")
                                        .font(.system(size: 14, weight: .medium))

                                    Image(systemName: "link.badge.minus")
                                        .font(.system(size: 14))
                                }
                                .foregroundColor(.red)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(8)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)

                // Guardar Cambios Button
                Button {
                    saveChanges()
                } label: {
                    Text("Guardar Cambios")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.brandPrimary)
                        .cornerRadius(25)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .padding(.bottom, 32)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Editar Perfil")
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
        .alert("Desvincular cuenta de Google", isPresented: $showingDesconectarAlert) {
            Button("Cancelar", role: .cancel) { }
            Button("Desvincular", role: .destructive) {
                isGoogleConnected = false
            }
        } message: {
            Text("¿Estás seguro de que deseas desvincular tu cuenta de Google?")
        }
        .onChange(of: selectedPhotoItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    profileImage = Image(uiImage: uiImage)
                }
            }
        }
    }

    private func saveChanges() {
        // TODO: Implement save changes to backend
        dismiss()
    }
}

#Preview {
    NavigationStack {
        EditarPerfilView()
    }
}
