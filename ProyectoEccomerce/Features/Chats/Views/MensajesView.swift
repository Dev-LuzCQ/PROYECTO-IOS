import SwiftUI

struct MensajesView: View {
    @EnvironmentObject var coordinator: AppCoordinator
    @State private var searchText: String = ""
    @State private var chats: [Chat] = Chat.mock

    var filteredChats: [Chat] {
        if searchText.isEmpty {
            return chats
        }
        return chats.filter { $0.userName.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header decorativo
            HStack {
                Spacer()

                Text("Mensajes")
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
                        // TODO: Opciones de mensajes
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 18))
                            .foregroundColor(.primary)
                            .frame(width: 40, height: 40)
                            .rotationEffect(.degrees(90))
                    }
                    .padding(.trailing, 16)
                }
            )

            Divider()

            // Barra de búsqueda
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                    .font(.system(size: 18))

                TextField("", text: $searchText)
                    .foregroundColor(.primary)
                    .font(.system(size: 16))
                    .placeholder(when: searchText.isEmpty) {
                        Text("Buscar")
                            .foregroundColor(Color(.placeholderText))
                            .font(.system(size: 16))
                    }

                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .fill(Color(.systemGray6))
            )
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            // Actividad Section (círculos de usuarios activos)
            if searchText.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Actividad")
                        .font(.system(size: 18, weight: .bold))
                        .padding(.horizontal, 16)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(chats.filter { $0.isOnline }.prefix(5)) { chat in
                                Button {
                                    coordinator.push(.chatDetail(chatId: chat.id, userName: chat.userName))
                                } label: {
                                    VStack(spacing: 8) {
                                        ZStack(alignment: .topTrailing) {
                                            Circle()
                                                .stroke(Color.brandPrimary, lineWidth: 2)
                                                .frame(width: 64, height: 64)
                                                .overlay(
                                                    Circle()
                                                        .fill(Color(hex: chat.avatarColor))
                                                        .frame(width: 58, height: 58)
                                                        .overlay(
                                                            Text(chat.userName.prefix(1))
                                                                .font(.system(size: 20, weight: .semibold))
                                                                .foregroundColor(.white)
                                                        )
                                                )

                                            Circle()
                                                .fill(Color.green)
                                                .frame(width: 14, height: 14)
                                                .overlay(
                                                    Circle()
                                                        .stroke(Color.white, lineWidth: 2)
                                                )
                                        }

                                        Text(chat.userName.split(separator: " ").first ?? "")
                                            .font(.system(size: 12))
                                            .foregroundColor(.primary)
                                            .lineLimit(1)
                                    }
                                    .frame(width: 70)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.bottom, 16)
            }

            // Lista de mensajes
            Text("Mensajes")
                .font(.system(size: 18, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.bottom, 8)

            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(filteredChats) { chat in
                        ChatRowItem(chat: chat) {
                            coordinator.push(.chatDetail(chatId: chat.id, userName: chat.userName))
                        }
                        .padding(.horizontal, 16)

                        if chat.id != filteredChats.last?.id {
                            Divider()
                                .padding(.leading, 88)
                        }
                    }
                }
            }
        }
        .background(Color(.systemBackground))
    }
}

// Extension for placeholder
extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content
    ) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

#Preview {
    NavigationStack {
        MensajesView()
            .environmentObject(AppCoordinator())
    }
}
