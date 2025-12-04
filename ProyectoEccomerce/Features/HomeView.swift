import SwiftUI
import Combine

struct HomeView: View {
    @EnvironmentObject var coordinator: AppCoordinator
    @State private var currentPage = 0
    
    // Timer para auto-scroll
    let timer = Timer.publish(every: 3, on: .main, in: .common).autoconnect()
    
    // Datos del carousel
    private let pages: [(image: String, title: String, subtitle: String)] = [
        ("onboarding-fashion", "Encuentra lo que más te gusta.", "Explora miles de productos seleccionados especialmente para ti."),
        ("onboarding-style", "Moda en todos los estilos.", "Descubre ropa, accesorios y mucho más en todas las tallas y colores."),
        ("onboarding-payment", "Pagos confiables.", "Descubre ropa, accesorios y mucho más en todas las tallas y colores.")
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Carousel con TabView
            TabView(selection: $currentPage) {
                ForEach(0..<pages.count, id: \.self) { index in
                    OnboardingPage(
                        imageName: pages[index].image,
                        title: pages[index].title,
                        subtitle: pages[index].subtitle
                    )
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(maxHeight: .infinity)
            .onReceive(timer) { _ in
                withAnimation(.easeInOut(duration: 0.5)) {
                    currentPage = (currentPage + 1) % pages.count
                }
            }
            
            // Indicadores de página (dots)
            HStack(spacing: 8) {
                ForEach(0..<pages.count, id: \.self) { index in
                    Circle()
                        .fill(currentPage == index ? Color(red: 236/255, green: 68/255, blue: 102/255) : Color.gray.opacity(0.3))
                        .frame(width: 8, height: 8)
                }
            }
            .padding(.bottom, 24)
            
            // Botones
            VStack(spacing: 16) {
                PrimaryButton("Crear una cuenta") {
                    coordinator.showCreateAccount()
                }
                
                Button {
                    coordinator.showLogin()
                } label: {
                    Text("Ya tienes una cuenta?")
                        .font(.subheadline)
                        .foregroundColor(Color(red: 236/255, green: 68/255, blue: 102/255))
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        .navigationBarHidden(true)
    }
}

// Vista individual de cada página del onboarding
struct OnboardingPage: View {
    let imageName: String
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 20) {
            // Imagen principal
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(width: 350, height: 480)
                .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
                .padding(.top, 40)
            
            // Título
            Text(title)
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .fixedSize(horizontal: false, vertical: true)
            
            // Subtítulo
            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .fixedSize(horizontal: false, vertical: true)
                .lineLimit(nil)
            
            Spacer()
        }
    }
}

// #Preview {
//     NavigationStack {
//         HomeView()
//             .environmentObject(AppCoordinator())
//     }
// }
