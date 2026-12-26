import SwiftAST
import XCTest

@SyntaxNodeActor
class FunctionIdentifierTests: XCTestCase {
    func testIdentifierDescription() async {
        XCTAssertEqual(
            FunctionIdentifier(name: "function", argumentLabels: []).description,
            "function()"
        )
        XCTAssertEqual(
            FunctionIdentifier(name: "function", argumentLabels: [nil]).description,
            "function(_:)"
        )
        XCTAssertEqual(
            FunctionIdentifier(name: "function", argumentLabels: ["a"]).description,
            "function(a:)"
        )
        XCTAssertEqual(
            FunctionIdentifier(name: "function", argumentLabels: ["a", nil, "b"]).description,
            "function(a:_:b:)"
        )
    }
}
