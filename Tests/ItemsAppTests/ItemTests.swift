import XCTest
@testable import ItemsApp

/// Existing test target: no coverage yet for SharedRepository.
final class ItemTests: XCTestCase {
    func testItemInitializerDefaults() {
        let item = Item(id: "1", title: "First")
        XCTAssertEqual(item.revision, 0)
        XCTAssertEqual(item.title, "First")
    }
}
