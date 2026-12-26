import Testing

@testable import SwiftAST

struct ConditionalClauseTests {
    @Test
    func parent() {
        let pattern = Pattern.expression(.identifier("b"))
        let exp = Expression.identifier("a")
        let clause = makeElement(pattern: pattern, expression: exp)

        let sut = makeSut([clause])

        #expect(sut === clause.parent)
        #expect(clause === pattern.subExpressions[0].parent)
        #expect(clause === exp.parent)
    }

    @Test
    func copy_copiesMetadata() {
        let patternExp = Expression.identifier("b")
        let pattern = Pattern.expression(patternExp)
        let exp = Expression.identifier("a")
        let clause = makeElement(pattern: pattern, expression: exp)
        let sut = makeSut([clause])

        patternExp.metadata["metadata"] = 0
        exp.metadata["metadata"] = 1
        clause.metadata["metadata"] = 2
        sut.metadata["metadata"] = 3

        let copy = sut.copy()

        #expect(copy.clauses[0].pattern?.subExpressions[0].metadata["metadata"] as? Int == 0)
        #expect(copy.clauses[0].expression.metadata["metadata"] as? Int == 1)
        #expect(copy.clauses[0].metadata["metadata"] as? Int == 2)
        #expect(copy.metadata["metadata"] as? Int == 3)
    }
}

// MARK: - Test internals

private func makeSut(_ clauses: [ConditionalClauseElement]) -> ConditionalClauses {
    .init(clauses: clauses)
}

private func makeElement(pattern: SwiftAST.Pattern? = nil, expression: SwiftAST.Expression) -> ConditionalClauseElement {
    .init(pattern: pattern, expression: expression)
}
