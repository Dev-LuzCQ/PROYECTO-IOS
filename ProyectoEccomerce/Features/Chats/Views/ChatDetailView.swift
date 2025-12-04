import SwiftUI

struct ChatDetailView: View {
    let chatId: String
    let userName: String
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var coordinator: AppCoordinator
    @State private var messageText: String = ""
    @State private var messages: [Message] = Message.mockConversation

    var body: some View {
        VStack(spacing: 0) {
            // Custom Header
            HStack(spacing: 12) {
                // Back button
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.primary)
                }

                // Avatar
                Circle()
                    .fill(Color.brandPrimary)
                    .frame(width: 44, height: 44)
                    .overlay(
                        Text(userName.prefix(1))
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                    )

                // User info
                VStack(alignment: .leading, spacing: 2) {
                    Text(userName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)

                    Text("Online")
                        .font(.system(size: 12))
                        .foregroundColor(.green)
                }

                Spacer()

                // Video call button
                Button {
                    // TODO: Video call
                } label: {
                    Image(systemName: "video.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.primary)
                        .frame(width: 40, height: 40)
                        .background(Color(.systemGray6))
                        .clipShape(Circle())
                }

                // Phone call button
                Button {
                    // TODO: Phone call
                } label: {
                    Image(systemName: "phone.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.primary)
                        .frame(width: 40, height: 40)
                        .background(Color(.systemGray6))
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(.systemBackground))

            Divider()

            // Messages ScrollView
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(messages) { message in
                        MessageBubble(message: message)
                    }
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))

            // Input bar
            HStack(spacing: 12) {
                // Camera button
                Button {
                    // TODO: Open camera
                } label: {
                    Image(systemName: "camera")
                        .font(.system(size: 20))
                        .foregroundColor(.gray)
                }

                // Text field
                HStack(spacing: 8) {
                    TextField("Escribe un mensaje", text: $messageText)
                        .font(.system(size: 16))
                        .padding(.vertical, 10)

                    // Emoji/attachment buttons
                    Button {
                        // TODO: Microphone or voice message
                    } label: {
                        Image(systemName: "mic")
                            .font(.system(size: 18))
                            .foregroundColor(.gray)
                    }

                    Button {
                        // TODO: Attach file
                    } label: {
                        Image(systemName: "link")
                            .font(.system(size: 18))
                            .foregroundColor(.gray)
                    }
                }
                .padding(.horizontal, 12)
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .fill(Color(.systemGray6))
                )

                // Send button
                Button {
                    sendMessage()
                } label: {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(Color.brandPrimary)
                        )
                }
                .disabled(messageText.isEmpty)
                .opacity(messageText.isEmpty ? 0.5 : 1.0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(.systemBackground))
        }
        .navigationBarHidden(true)
    }

    private func sendMessage() {
        guard !messageText.isEmpty else { return }

        let newMessage = Message(
            id: UUID().uuidString,
            text: messageText,
            timestamp: "Ahora",
            isFromMe: true,
            productInfo: nil
        )

        messages.append(newMessage)
        messageText = ""
    }
}

// MARK: - Message Bubble Component
struct MessageBubble: View {
    let message: Message

    var body: some View {
        HStack {
            if message.isFromMe {
                Spacer()
            }

            VStack(alignment: message.isFromMe ? .trailing : .leading, spacing: 4) {
                if let productInfo = message.productInfo {
                    // Product message card
                    VStack(alignment: .leading, spacing: 12) {
                        Text(message.text)
                            .font(.system(size: 15))
                            .foregroundColor(.white)

                        // Product card
                        HStack(spacing: 12) {
                            Image(productInfo.imageName)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 60, height: 60)
                                .clipShape(RoundedRectangle(cornerRadius: 8))

                            VStack(alignment: .leading, spacing: 4) {
                                Text(productInfo.name)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.white)
                                    .lineLimit(2)

                                Text("Cantidad: \(productInfo.quantity)")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.9))
                            }

                            Spacer()
                        }
                        .padding(12)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(12)

                        Text("Ahmir ha pagado $\(String(format: "%.2f", productInfo.price)). Haz clic en este enlace mix&match.com/payment/success/id=232")
                            .font(.system(size: 13))
                            .foregroundColor(.white)
                    }
                    .padding(12)
                    .background(Color.brandPrimary)
                    .cornerRadius(16)
                    .frame(maxWidth: 280)
                } else {
                    // Regular text message
                    Text(message.text)
                        .font(.system(size: 15))
                        .foregroundColor(message.isFromMe ? .white : .primary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(
                            message.isFromMe ?
                            Color.brandPrimary :
                            Color(.systemGray6)
                        )
                        .cornerRadius(18)
                }

                Text(message.timestamp)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }

            if !message.isFromMe {
                Spacer()
            }
        }
    }
}

#Preview {
    NavigationStack {
        ChatDetailView(chatId: "1", userName: "Alexander E.P")
            .environmentObject(AppCoordinator())
    }
}
