import Foundation

/// Shared cache + network repository.
///
/// The actor prevents data races on `cache`, but both methods suspend at an
/// `await` between reading state and acting on it, so other callers can run
/// in between (actor reentrancy).
public actor SharedRepository {
    private let service: ItemService
    private var cache: [String: Item] = [:]

    public init(service: ItemService) {
        self.service = service
    }

    /// Returns the cached item, or fetches it from the service.
    public func fetchItem(id: String) async throws -> Item {
        if let cached = cache[id] {
            return cached
        }
        // Suspension point: other callers for the same id also see an empty cache.
        let item = try await service.fetch(id: id)
        cache[id] = item
        return item
    }

    /// Saves an item and updates the cache with the server's response.
    public func updateItem(_ item: Item) async throws -> Item {
        // Suspension point: two saves can finish in a different order than they started.
        let saved = try await service.save(item)
        cache[saved.id] = saved
        return saved
    }

    public func cachedItem(id: String) -> Item? {
        cache[id]
    }

    public func clearCache() {
        cache.removeAll()
    }
}
