import Foundation

public struct Item: Sendable, Equatable, Identifiable {
    public let id: String
    public var title: String
    public var revision: Int

    public init(id: String, title: String, revision: Int = 0) {
        self.id = id
        self.title = title
        self.revision = revision
    }
}
