import XCTest
import CartDomain

final class CheckoutTests: XCTestCase {
    private final class RecordingDiscount: DiscountStrategy {
        private let discount: Int
        private(set) var receivedSubtotals: [Int] = []
        init(_ discount: Int) { self.discount = discount }
        func discountCents(for subtotalCents: Int) -> Int {
            receivedSubtotals.append(subtotalCents)
            return discount
        }
    }

    private func appleCart() throws -> Cart {
        var cart = Cart()
        try cart.add(Product(id: "apple", name: "Apple", priceCents: 125))
        return cart
    }

    func testStrategyIsAskedOnceWithSubtotal() throws {
        let strategy = RecordingDiscount(25)
        XCTAssertEqual(try checkoutTotal(cart: appleCart(), strategy: strategy), 100)
        XCTAssertEqual(strategy.receivedSubtotals, [125])
    }

    func testBoundaryDiscountsAreValid() throws {
        XCTAssertEqual(try checkoutTotal(cart: appleCart(), strategy: RecordingDiscount(0)), 125)
        XCTAssertEqual(try checkoutTotal(cart: appleCart(), strategy: RecordingDiscount(125)), 0)
        XCTAssertEqual(try checkoutTotal(cart: Cart(), strategy: RecordingDiscount(0)), 0)
    }

    func testDiscountOutsideRangeThrows() throws {
        for discount in [-1, 126, Int.min, Int.max] {
            XCTAssertThrowsError(try checkoutTotal(cart: appleCart(), strategy: RecordingDiscount(discount))) {
                XCTAssertEqual($0 as? CheckoutError, .invalidDiscount)
            }
        }
    }

    func testCartOverflowIsPropagated() throws {
        var cart = try appleCart()
        try cart.add(Product(id: "x", name: "X", priceCents: Int.max))
        let strategy = RecordingDiscount(0)
        XCTAssertThrowsError(try checkoutTotal(cart: cart, strategy: strategy)) {
            XCTAssertEqual($0 as? CartError, .overflow)
        }
        XCTAssertTrue(strategy.receivedSubtotals.isEmpty)
    }
}
