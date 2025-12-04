import SwiftUI

struct AyudaSoporteView: View {
    @Environment(\.dismiss) var dismiss
    @State private var showingCallAlert = false
    @State private var showingEmailAlert = false

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Ayuda y Soporte")
                        .font(.system(size: 24, weight: .bold))

                    Text("¿Necesitas ayuda? Contáctanos")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.top, 24)

                // Contact Methods
                VStack(spacing: 16) {
                    // Phone Contact
                    ContactMethodCard(
                        icon: "phone.fill",
                        iconColor: .green,
                        title: "Teléfono",
                        subtitle: "+51 900 818 835",
                        description: "Llámanos de Lunes a Viernes\n9:00 AM - 6:00 PM"
                    ) {
                        showingCallAlert = true
                    }

                    // Email Contact
                    ContactMethodCard(
                        icon: "envelope.fill",
                        iconColor: .blue,
                        title: "Correo Electrónico",
                        subtitle: "dev.alexander.estrada@gmail.com",
                        description: "Respuesta en 24-48 horas"
                    ) {
                        showingEmailAlert = true
                    }

                    // WhatsApp Contact
                    ContactMethodCard(
                        icon: "message.fill",
                        iconColor: Color(hex: "#25D366"),
                        title: "WhatsApp",
                        subtitle: "+51 900 818 835",
                        description: "Chatea con nosotros"
                    ) {
                        openWhatsApp()
                    }
                }
                .padding(.horizontal, 16)

                // FAQ Section
                VStack(alignment: .leading, spacing: 16) {
                    Text("Preguntas Frecuentes")
                        .font(.system(size: 18, weight: .bold))
                        .padding(.horizontal, 16)

                    VStack(spacing: 12) {
                        FAQItem(
                            question: "¿Cómo puedo rastrear mi pedido?",
                            answer: "Puedes rastrear tu pedido desde la sección 'Órdenes' en la app. Recibirás actualizaciones por correo y notificaciones push."
                        )

                        FAQItem(
                            question: "¿Cuál es la política de devoluciones?",
                            answer: "Aceptamos devoluciones dentro de los 30 días posteriores a la compra. El producto debe estar en su estado original y sin usar."
                        )

                        FAQItem(
                            question: "¿Qué métodos de pago aceptan?",
                            answer: "Aceptamos tarjetas de crédito, débito, billeteras digitales y transferencias bancarias."
                        )

                        FAQItem(
                            question: "¿Cuánto tiempo tarda el envío?",
                            answer: "El tiempo de envío varía según tu ubicación. Generalmente entre 3-7 días hábiles para envíos nacionales."
                        )
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.top, 16)

                // Support Hours
                VStack(spacing: 12) {
                    Text("Horario de Atención")
                        .font(.system(size: 16, weight: .semibold))

                    VStack(spacing: 8) {
                        HStack {
                            Text("Lunes - Viernes")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                            Spacer()
                            Text("9:00 AM - 6:00 PM")
                                .font(.system(size: 14, weight: .medium))
                        }

                        HStack {
                            Text("Sábados")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                            Spacer()
                            Text("9:00 AM - 1:00 PM")
                                .font(.system(size: 14, weight: .medium))
                        }

                        HStack {
                            Text("Domingos")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                            Spacer()
                            Text("Cerrado")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.red)
                        }
                    }
                    .padding(16)
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(.systemGray5), lineWidth: 1)
                    )
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .padding(.bottom, 32)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Ayuda y Soporte")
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
        .alert("Llamar a Soporte", isPresented: $showingCallAlert) {
            Button("Cancelar", role: .cancel) { }
            Button("Llamar") {
                if let url = URL(string: "tel://51908188835") {
                    UIApplication.shared.open(url)
                }
            }
        } message: {
            Text("¿Deseas llamar a +51 908 188 35?")
        }
        .alert("Enviar Correo", isPresented: $showingEmailAlert) {
            Button("Cancelar", role: .cancel) { }
            Button("Enviar") {
                if let url = URL(string: "mailto:dev.alexander.estrada@gmail.com") {
                    UIApplication.shared.open(url)
                }
            }
        } message: {
            Text("Se abrirá tu aplicación de correo para contactar a soporte.")
        }
    }

    private func openWhatsApp() {
        let phoneNumber = "51908188835"
        let message = "Hola, necesito ayuda con..."
        let urlString = "https://wa.me/\(phoneNumber)?text=\(message.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"

        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Contact Method Card
struct ContactMethodCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    let description: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(iconColor.opacity(0.1))
                        .frame(width: 56, height: 56)

                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(iconColor)
                }

                // Content
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)

                    Text(subtitle)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.brandPrimary)

                    Text(description)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gray)
            }
            .padding(16)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(.systemGray5), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - FAQ Item
struct FAQItem: View {
    let question: String
    let answer: String
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack {
                    Text(question)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.gray)
                }
            }
            .buttonStyle(PlainButtonStyle())

            if isExpanded {
                Text(answer)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .lineSpacing(4)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(16)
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
        AyudaSoporteView()
    }
}
