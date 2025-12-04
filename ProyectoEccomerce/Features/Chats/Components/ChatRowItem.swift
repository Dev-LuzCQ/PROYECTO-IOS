import SwiftUI

struct ChatRowItem: View {
    let chat: Chat
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Avatar
                ZStack(alignment: .bottomTrailing) {
                    Circle()
                        .fill(Color(hex: chat.avatarColor))
                        .frame(width: 60, height: 60)
                        .overlay(
                            Text(chat.userName.prefix(1))
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundColor(.white)
                        )

                    // Online indicator
                    if chat.isOnline {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 16, height: 16)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: 2)
                            )
                            .offset(x: 2, y: 2)
                    }
                }

                // Chat info
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(chat.userName)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)

                        Spacer()

                        Text(chat.timestamp)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text(chat.lastMessage)
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                            .lineLimit(1)

                        Spacer()

                        if chat.unreadCount > 0 {
                            ZStack {
                                Circle()
                                    .fill(Color.brandPrimary)
                                    .frame(width: 20, height: 20)

                                Text("\(chat.unreadCount)")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                }
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    VStack {
        ChatRowItem(chat: Chat.mock[0]) {}
        ChatRowItem(chat: Chat.mock[1]) {}
        ChatRowItem(chat: Chat.mock[3]) {}
    }
    .padding()
}
