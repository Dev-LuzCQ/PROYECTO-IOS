import SwiftUI

struct SheetVerifySuccess: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var coordinator: AppCoordinator
    
    @State private var countdown: Int = 5
    @State private var timer: Timer?
    
    var body: some View {
        VStack(spacing: 24) {
            // Indicador visual del sheet
            Capsule()
                .fill(Color(.systemGray4))
                .frame(width: 40, height: 5)
                .padding(.top, 12)
            
            Spacer()
            
            // Icono de éxito
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.1))
                    .frame(width: 160, height: 160)
                
                Circle()
                    .fill(Color.green)
                    .frame(width: 120, height: 120)
                
                Image(systemName: "checkmark")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(.bottom, 16)
            
            // Título
            Text("Registro exitoso")
                .font(.title2)
                .fontWeight(.bold)
            
            // Descripción
            Text("¡Felicidades! tu cuenta ya ha sido creada. Por favor inicia sesión para obtener una experiencia increíble.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Spacer()
            
            // Contador regresivo
            Text("Redirigiendo en \(countdown) segundos...")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.bottom, 8)
            
            // Botón Iniciar Sesión
            PrimaryButton("Inicia Sesion") {
                stopTimerAndNavigate()
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 32)
        }
        .onAppear {
            startCountdown()
        }
        .onDisappear {
            stopTimer()
        }
    }
    
    // MARK: - Methods
    private func startCountdown() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if countdown > 1 {
                countdown -= 1
            } else {
                stopTimerAndNavigate()
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func stopTimerAndNavigate() {
        stopTimer()
        dismiss()
        // Limpiar todo el stack y navegar al login
        coordinator.popToRoot()
        coordinator.push(.login)
    }
}

// MARK: - Preview
#Preview {
    SheetVerifySuccess()
        .environmentObject(AppCoordinator())
        .presentationDetents([.medium])
}