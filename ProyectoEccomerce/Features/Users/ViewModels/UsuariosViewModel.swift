import Foundation
import Combine

final class UsuariosViewModel: ObservableObject {
    @Published var items: [Usuario] = []
    @Published var isLoading = false
    @Published var error: String?

    private let service: UsuariosService
    private var nextPage: Int? = 1
    private let pageSize = 10

    init(service: UsuariosService = UsuariosService()) {
        self.service = service
    }

    @MainActor
    func reload() async {
        nextPage = 1
        items.removeAll()
        await loadMore()
    }

    @MainActor
    func loadMoreIfNeeded(current item: Usuario) async {
        guard let last = items.last, last.id == item.id else { return }
        await loadMore()
    }

    @MainActor
    func loadMore() async {
        guard !isLoading, let page = nextPage else { return }
        isLoading = true; defer { isLoading = false }
        do {
            let pageData = try await service.fetch(page: page, size: pageSize)
            items.append(contentsOf: pageData.data)
            nextPage = pageData.next
        } catch {
            self.error = (error as? LocalizedError)?.errorDescription ?? "Error"
        }
    }
}

