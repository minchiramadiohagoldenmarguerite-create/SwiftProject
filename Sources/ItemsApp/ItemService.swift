import Foundation

/// Remote API abstraction used by the repository.
public protocol ItemService: Sendable {
    func fetch(id: String) async throws -> Item
    func save(_ item: Item) async throws -> Item
}

/// Mock server with simulated latency. It counts every network call so the
/// effect of the repository bug can be measured.
public actor MockItemService: ItemService {
    public private(set) var fetchCount = 0
    public private(set) var saveCount = 0
    private let latencyNanoseconds: UInt64

    public init(latencyMilliseconds: UInt64 = 30) {
        self.latencyNanoseconds = latencyMilliseconds * 1_000_000
    }

    public func fetch(id: String) async throws -> Item {
        fetchCount += 1
        try await Task.sleep(nanoseconds: latencyNanoseconds)
        return Item(id: id, title: "Item \(id)", revision: 0)
    }

    public func save(_ item: Item) async throws -> Item {
        saveCount += 1
        // Later revisions get shorter latency so saves can complete out of order.
        let jitter = UInt64(max(0, 5 - item.revision)) * 5_000_000
        try await Task.sleep(nanoseconds: latencyNanoseconds + jitter)
        return item
    }

    public func resetCounters() {
        fetchCount = 0
        saveCount = 0
    }
}
