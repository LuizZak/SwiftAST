import Testing

@testable import SwiftAST

struct IfExpressionTests {
    @Test
    func ifLet() {
        let sut = IfExpression.ifLet(.identifier("a"), .identifier("b"), body: [
            .expression(.identifier("c")),
        ])

        #expect(sut.conditionalClauses.clauses == [
            .init(
                pattern: .valueBindingPattern(constant: true, .identifier("a")),
                expression: .identifier("b")
            ),
        ])
        #expect(sut.body == [
            .expression(.identifier("c"))
        ])
    }
}
