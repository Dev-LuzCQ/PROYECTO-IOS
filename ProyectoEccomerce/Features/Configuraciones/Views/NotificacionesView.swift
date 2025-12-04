import SwiftUI

struct NotificacionesView: View {
    @Environment(\.dismiss) var dismiss
    @State private var pagosEnabled: Bool = true
    @State private var seguimientoEnabled: Bool = true
    @State private var ordenCompletaEnabled: Bool = true
    @State private var notificacionesEnabled: Bool = true

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header Text
                VStack(alignment: .leading, spacing: 8) {
                    Text("Notificaciones")
                        .font(.system(size: 24, weight: .bold))

                    Text("Configura tus preferencias de notificaciones")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.top, 24)

                // Notification Toggles
                VStack(spacing: 16) {
                    NotificationToggleRow(
                        title: "Pagos",
                        isEnabled: $pagosEnabled
                    )

                    NotificationToggleRow(
                        title: "Seguimiento",
                        isEnabled: $seguimientoEnabled
                    )

                    NotificationToggleRow(
                        title: "Orden Completa",
                        isEnabled: $ordenCompletaEnabled
                    )

                    NotificationToggleRow(
                        title: "Notificaciones",
                        isEnabled: $notificacionesEnabled
                    )
                }
                .padding(.horizontal, 16)

                Spacer()
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Notificaciones")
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

struct NotificationToggleRow: View {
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
        NotificacionesView()
    }
}
