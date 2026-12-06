import XCTest
import CartDomain

final class CartTests: XCTestCase {
    private let apple = Product(id: "apple", name: "Apple", priceCents: 125)
    private let tea = Product(id: "tea", name: "Tea", priceCents: 340)

    func testNewCartIsEmpty() throws {
        let cart = Cart()
        XCTAssertTrue(cart.lines.isEmpty)
        XCTAssertEqual(try cart.subtotalCents(), 0)
    }

    func testLinesKeepFirstAdditionOrder() throws {
        var cart = Cart()
        try cart.add(apple)
        try cart.add(tea)
        try cart.add(apple)
        XCTAssertEqual(cart.lines, [CartLine(product: apple, quantity: 2), CartLine(product: tea, quantity: 1)])
        XCTAssertEqual(try cart.subtotalCents(), 590)
    }

    func testRemoveDecrementsAndDeletesLine() throws {
        var cart = Cart()
        try cart.add(apple)
        try cart.add(apple)
        try cart.remove(id: "apple")
        XCTAssertEqual(cart.lines, [CartLine(product: apple, quantity: 1)])
        try cart.remove(id: "apple")
        XCTAssertTrue(cart.lines.isEmpty)
    }

    func testReaddedProductMovesToEnd() throws {
        var cart = Cart()
        try cart.add(apple)
        try cart.add(tea)
        try cart.remove(id: "apple")
        try cart.add(apple)
        XCTAssertEqual(cart.lines.map(\.product), [tea, apple])
    }

    func testRemovingUnknownProductKeepsCart() throws {
        var cart = Cart()
        try cart.add(apple)
        XCTAssertThrowsError(try cart.remove(id: "tea")) {
            XCTAssertEqual($0 as? CartError, .unknownProduct)
        }
        XCTAssertEqual(cart.lines, [CartLine(product: apple, quantity: 1)])
    }

    func testInvalidProductsDoNotChangeCart() throws {
        var cart = Cart()
        try cart.add(apple)
        let invalid = [
            Product(id: "", name: "Apple", priceCents: 1),
            Product(id: "b", name: "", priceCents: 1),
            Product(id: "b", name: "Banana", priceCents: -1),
            Product(id: "apple", name: "Green apple", priceCents: 125),
            Product(id: "apple", name: "Apple", priceCents: 126)
        ]
        for product in invalid {
            XCTAssertThrowsError(try cart.add(product)) {
                XCTAssertEqual($0 as? CartError, .invalidProduct)
            }
        }
        XCTAssertEqual(cart.lines, [CartLine(product: apple, quantity: 1)])
    }

    func testWhitespaceNameAndZeroPriceAreAllowed() throws {
        var cart = Cart()
        try cart.add(Product(id: "free", name: "   ", priceCents: 0))
        XCTAssertEqual(cart.lines.count, 1)
        XCTAssertEqual(try cart.subtotalCents(), 0)
    }

    func testLineTotalOverflowThrows() throws {
        var cart = Cart()
        let expensive = Product(id: "x", name: "X", priceCents: Int.max)
        try cart.add(expensive)
        XCTAssertEqual(try cart.subtotalCents(), Int.max)
        try cart.add(expensive)
        XCTAssertThrowsError(try cart.subtotalCents()) {
            XCTAssertEqual($0 as? CartError, .overflow)
        }
    }

    func testSumOverflowThrows() throws {
        var cart = Cart()
        try cart.add(Product(id: "x", name: "X", priceCents: Int.max))
        try cart.add(apple)
        XCTAssertThrowsError(try cart.subtotalCents()) {
            XCTAssertEqual($0 as? CartError, .overflow)
        }
    }
}
