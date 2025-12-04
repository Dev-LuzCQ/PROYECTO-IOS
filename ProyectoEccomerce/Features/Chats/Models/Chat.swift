import Foundation

struct Chat: Identifiable {
    let id: String
    let userName: String
    let lastMessage: String
    let timestamp: String
    let isOnline: Bool
    let unreadCount: Int
    let avatarColor: String

    static let mock: [Chat] = [
        Chat(
            id: "1",
            userName: "Alexander E.P",
            lastMessage: "Quieres separar el mouse?",
            timestamp: "23 min",
            isOnline: true,
            unreadCount: 1,
            avatarColor: "#e11d48"
        ),
        Chat(
            id: "2",
            userName: "Carlos",
            lastMessage: "Ya llegó tu pedido!",
            timestamp: "1 hora",
            isOnline: false,
            unreadCount: 0,
            avatarColor: "#3b82f6"
        ),
        Chat(
            id: "3",
            userName: "Emiliano",
            lastMessage: "Gracias por tu compra",
            timestamp: "2 horas",
            isOnline: true,
            unreadCount: 0,
            avatarColor: "#10b981"
        ),
        Chat(
            id: "4",
            userName: "Jean",
            lastMessage: "¿Cuándo llega mi orden?",
            timestamp: "1 día",
            isOnline: false,
            unreadCount: 3,
            avatarColor: "#f59e0b"
        ),
        Chat(
            id: "5",
            userName: "Ricardo",
            lastMessage: "Perfecto, muchas gracias!",
            timestamp: "2 días",
            isOnline: false,
            unreadCount: 0,
            avatarColor: "#8b5cf6"
        )
    ]
}

struct Message: Identifiable {
    let id: String
    let text: String
    let timestamp: String
    let isFromMe: Bool
    let productInfo: ProductMessageInfo?

    struct ProductMessageInfo {
        let name: String
        let quantity: Int
        let price: Double
        let paymentLink: String
        let imageName: String
    }

    static let mockConversation: [Message] = [
        Message(
            id: "1",
            text: "Hola, he comprado este producto:",
            timestamp: "10:15 AM",
            isFromMe: false,
            productInfo: Message.ProductMessageInfo(
                name: "Blusa Mujer Betsa Blanco",
                quantity: 1,
                price: 1100,
                paymentLink: "https://mix&match.com/payment/success/id=232",
                imageName: "product_casaca_mujer_beige"
            )
        ),
        Message(
            id: "2",
            text: "Envíalo pronto, ¿ok?",
            timestamp: "10:15 AM",
            isFromMe: false,
            productInfo: nil
        ),
        Message(
            id: "3",
            text: "Hola Ahmir, gracias por comprar nuestro producto.",
            timestamp: "10:30 AM",
            isFromMe: true,
            productInfo: nil
        ),
        Message(
            id: "4",
            text: "Tu paquete será empacado pronto.",
            timestamp: "10:31 AM",
            isFromMe: true,
            productInfo: nil
        )
    ]
}
