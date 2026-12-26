import Testing

@testable import SwiftAST

struct GuardStatementTests {
    @Test
    func guardLet() {
        let sut = GuardStatement.guardLet(.identifier("a"), .identifier("b"), else: [
            .expression(.identifier("c")),
        ])

        #expect(sut.conditionalClauses.clauses == [
            .init(
                pattern: .valueBindingPattern(constant: true, .identifier("a")),
                expression: .identifier("b")
            ),
        ])
        #expect(sut.elseBody == [
            .expression(.identifier("c"))
        ])
    }
}
