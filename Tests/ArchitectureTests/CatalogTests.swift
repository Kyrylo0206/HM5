import XCTest
import CartDomain
import CatalogData

final class CatalogTests: XCTestCase {
    private struct TransportError: Error, Equatable {}

    private let json = Data("""
    [{"id":"tea","name":"Tea","priceCents":340},
     {"id":"apple","name":"Apple","priceCents":125}]
    """.utf8)

    private let expected = [
        Product(id: "tea", name: "Tea", priceCents: 340),
        Product(id: "apple", name: "Apple", priceCents: 125)
    ]

    func testLocalCatalogKeepsArrayOrder() throws {
        XCTAssertEqual(try LocalCatalog(data: json).load(), expected)
        XCTAssertEqual(try LocalCatalog(data: Data("[]".utf8)).load(), [])
    }

    func testLocalCatalogDoesNotValidateProducts() throws {
        let data = Data(#"[{"id":"","name":"","priceCents":-5}]"#.utf8)
        XCTAssertEqual(try LocalCatalog(data: data).load(), [Product(id: "", name: "", priceCents: -5)])
    }

    func testLocalCatalogPropagatesDecodingErrors() {
        for text in ["not json", "{}", #"[{"id":"a","name":"A"}]"#] {
            XCTAssertThrowsError(try LocalCatalog(data: Data(text.utf8)).load()) {
                XCTAssertTrue($0 is DecodingError)
            }
        }
    }

    func testRemoteCatalogFetchesOncePerLoad() throws {
        var calls = 0
        let catalog = RemoteCatalog { calls += 1; return self.json }
        XCTAssertEqual(calls, 0)
        XCTAssertEqual(try catalog.load(), expected)
        XCTAssertEqual(calls, 1)
        XCTAssertEqual(try catalog.load(), expected)
        XCTAssertEqual(calls, 2)
    }

    func testRemoteCatalogPropagatesErrors() {
        XCTAssertThrowsError(try RemoteCatalog { throw TransportError() }.load()) {
            XCTAssertEqual($0 as? TransportError, TransportError())
        }
        XCTAssertThrowsError(try RemoteCatalog { Data("oops".utf8) }.load()) {
            XCTAssertTrue($0 is DecodingError)
        }
    }
}
