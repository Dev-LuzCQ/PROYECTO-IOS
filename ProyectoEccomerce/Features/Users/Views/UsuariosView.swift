import SwiftUI

struct UsuariosView: View {
    // Inicialización segura para evitar el error del main actor
    @StateObject private var vm: UsuariosViewModel
    init() { _vm = StateObject(wrappedValue: UsuariosViewModel()) }

    var body: some View {
        NavigationStack {
            List {
                ForEach(vm.items, id: \.id) { u in
                    UsuarioRow(u: u)
                        .task { await vm.loadMoreIfNeeded(current: u) }
                }
                if vm.isLoading && !vm.items.isEmpty {
                    HStack { Spacer(); ProgressView(); Spacer() }
                        .listRowSeparator(.hidden)
                }
            }
            .listStyle(.plain)
            .overlay {
                if vm.isLoading && vm.items.isEmpty { ProgressView() }
                else if vm.items.isEmpty { EmptyStateView { await vm.reload() } }
            }
            .navigationTitle("Usuarios")
            .refreshable { await vm.reload() }
            .task { if vm.items.isEmpty { await vm.reload() } }
            .alert("Ups",
                   isPresented: Binding(get: { vm.error != nil }, set: { _ in vm.error = nil })) {
                Button("OK") { vm.error = nil }
            } message: { Text(vm.error ?? "") }
        }
    }
}

private struct UsuarioRow: View {
    let u: Usuario
    var body: some View {
        HStack(spacing: 12) {
            Circle().frame(width: 36, height: 36)
                .overlay(Text(String(u.nombre.prefix(1))).bold().foregroundStyle(.white))
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(u.nombre).font(.headline)
                    Spacer()
                    Tag(text: u.rol)
                }
                Text(u.email).font(.subheadline).foregroundStyle(.secondary)
                Text(u.activo ? "Activo" : "Inactivo").font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
    }
}

private struct Tag: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(.caption2).padding(.horizontal, 8).padding(.vertical, 4)
            .background(.gray.opacity(0.15)).clipShape(Capsule())
    }
}

private struct EmptyStateView: View {
    let retry: () async -> Void
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.3")
                .font(.largeTitle)
            Text("Sin usuarios").font(.headline)
            Button("Reintentar") { Task { await retry() } }
                .buttonStyle(.bordered)
        }
        .foregroundStyle(.secondary)
        .padding()
    }
}

