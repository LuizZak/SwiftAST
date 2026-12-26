import Testing

@testable import SwiftAST

struct IdentifierExpressionTests {
    @Test
    func equality() {
        let exp1 = Expression.identifier("a")
        let exp2 = Expression.identifier("a")
        let exp3 = Expression.identifier("a", argumentNames: ["foo"])
        let exp4 = Expression.identifier("a", argumentNames: ["foo"])

        #expect(exp1 == exp2)
        #expect(exp3 == exp4)
        #expect(exp1 != exp3)
        #expect(exp2 != exp3)
    }
}
