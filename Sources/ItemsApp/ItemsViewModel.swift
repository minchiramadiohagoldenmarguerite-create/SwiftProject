import Foundation
import Observation

@MainActor
@Observable
public final class ItemsViewModel {
    public private(set) var items: [Item] = []
    public private(set) var errorMessage: String?
    public private(set) var isLoading = false

    private let repository: SharedRepository

    public init(repository: SharedRepository) {
        self.repository = repository
    }

    /// Loads several items concurrently, e.g. when a list screen appears.
    public func loadItems(ids: [String]) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let loaded = try await withThrowingTaskGroup(of: Item.self) { group in
                for id in ids {
                    group.addTask { [repository] in
                        try await repository.fetchItem(id: id)
                    }
                }
                var results: [Item] = []
                for try await item in group {
                    results.append(item)
                }
                return results
            }
            items = loaded.sorted { $0.id < $1.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func rename(_ item: Item, to title: String) async {
        var edited = item
        edited.title = title
        edited.revision += 1
        do {
            let saved = try await repository.updateItem(edited)
            if let index = items.firstIndex(where: { $0.id == saved.id }) {
                items[index] = saved
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
