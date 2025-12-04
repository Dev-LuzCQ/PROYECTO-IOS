import SwiftUI

struct SeguridadView: View {
    @Environment(\.dismiss) var dismiss
    @State private var faceIDEnabled: Bool = false
    @State private var recordarContrasenaEnabled: Bool = true
    @State private var patronEnabled: Bool = true

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header Text
                VStack(alignment: .leading, spacing: 8) {
                    Text("Seguridad")
                        .font(.system(size: 24, weight: .bold))

                    Text("Configura tus opciones de seguridad")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.top, 24)

                // Security Toggles
                VStack(spacing: 16) {
                    SecurityToggleRow(
                        title: "Face ID",
                        isEnabled: $faceIDEnabled
                    )

                    SecurityToggleRow(
                        title: "Recordar Contraseña",
                        isEnabled: $recordarContrasenaEnabled
                    )

                    SecurityToggleRow(
                        title: "Patron",
                        isEnabled: $patronEnabled
                    )
                }
                .padding(.horizontal, 16)

                Spacer()
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Seguridad")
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
    }
}

struct SecurityToggleRow: View {
    let title: String
    @Binding var isEnabled: Bool

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(.primary)

            Spacer()

            Toggle("", isOn: $isEnabled)
                .labelsHidden()
                .tint(Color.brandPrimary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(.systemGray5), lineWidth: 1)
        )
    }
}

#Preview {
    NavigationStack {
        SeguridadView()
    }
}
