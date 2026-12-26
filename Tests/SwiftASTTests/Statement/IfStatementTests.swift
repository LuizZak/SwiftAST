import XCTest

@testable import SwiftAST

@SyntaxNodeActor
class IfExpressionTests: XCTestCase {
    func testIfLet() async {
        let sut = IfExpression.ifLet(.identifier("a"), .identifier("b"), body: [
            .expression(.identifier("c")),
        ])

        XCTAssertEqual(sut.conditionalClauses.clauses, [
            .init(
                pattern: .valueBindingPattern(constant: true, .identifier("a")),
                expression: .identifier("b")
            ),
        ])
        XCTAssertEqual(sut.body, [
            .expression(.identifier("c"))
        ])
    }
}
