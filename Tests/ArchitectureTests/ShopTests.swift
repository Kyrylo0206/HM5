import XCTest
import CartDomain
import CatalogData
import ShoppingApp

final class ShopTests: XCTestCase {
    private struct SourceError: Error {}

    private final class StubSource: CatalogSource {
        var result: Result<[Product], Error>
        var onLoad: () -> Void = {}
        private(set) var loadCount = 0
        init(_ products: [Product]) { result = .success(products) }
        func load() throws -> [Product] {
            loadCount += 1
            onLoad()
            return try result.get()
        }
    }

    private let apple = Product(id: "apple", name: "Apple", priceCents: 125)

    private func assertUnknownProduct(_ expression: @autoclosure () throws -> Void) {
        XCTAssertThrowsError(try expression()) {
            XCTAssertEqual($0 as? CartError, .unknownProduct)
        }
    }

    func testShopStartsIdleWithEmptyCart() {
        let source = StubSource([apple])
        let shop = Shop(source: source)
        XCTAssertEqual(shop.catalogState, .idle)
        XCTAssertTrue(shop.cart.lines.isEmpty)
        XCTAssertEqual(source.loadCount, 0)
        assertUnknownProduct(try shop.add(id: "apple"))
    }

    func testLoadingStateIsVisibleInsideSource() {
        let source = StubSource([apple])
        let shop = Shop(source: source)
        var observed: [CatalogState] = []
        source.onLoad = { observed.append(shop.catalogState) }
        shop.reload()
        shop.reload()
        XCTAssertEqual(observed, [.loading, .loading])
        XCTAssertEqual(source.loadCount, 2)
        XCTAssertEqual(shop.catalogState, .loaded([apple]))
    }

    func testEmptyCatalogIsLoaded() {
        let shop = Shop(source: StubSource([]))
        shop.reload()
        XCTAssertEqual(shop.catalogState, .loaded([]))
        assertUnknownProduct(try shop.add(id: "apple"))
    }

    func testAddUsesFirstProductWithId() throws {
        let other = Product(id: "apple", name: "Other apple", priceCents: 999)
        let shop = Shop(source: StubSource([apple, other]))
        shop.reload()
        try shop.add(id: "apple")
        try shop.add(id: "apple")
        XCTAssertEqual(shop.cart.lines, [CartLine(product: apple, quantity: 2)])
        assertUnknownProduct(try shop.add(id: "tea"))
    }

    func testFailedReloadKeepsCartAndAllowsRemove() throws {
        let source = StubSource([apple])
        let shop = Shop(source: source)
        shop.reload()
        try shop.add(id: "apple")
        source.result = .failure(SourceError())
        shop.reload()
        XCTAssertEqual(shop.catalogState, .failed)
        XCTAssertEqual(shop.cart.lines, [CartLine(product: apple, quantity: 1)])
        assertUnknownProduct(try shop.add(id: "apple"))
        try shop.remove(id: "apple")
        XCTAssertTrue(shop.cart.lines.isEmpty)
        assertUnknownProduct(try shop.remove(id: "apple"))
    }

    func testCartRejectsChangedProductAfterReload() throws {
        let source = StubSource([apple])
        let shop = Shop(source: source)
        shop.reload()
        try shop.add(id: "apple")
        source.result = .success([Product(id: "apple", name: "Apple", priceCents: 200)])
        shop.reload()
        XCTAssertThrowsError(try shop.add(id: "apple")) {
            XCTAssertEqual($0 as? CartError, .invalidProduct)
        }
        XCTAssertEqual(shop.cart.lines, [CartLine(product: apple, quantity: 1)])
    }
}
