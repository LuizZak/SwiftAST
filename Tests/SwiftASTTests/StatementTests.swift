import SwiftAST
import Testing

struct StatementTests {
    @Test
    func creatingCompoundStatementWithLiteralProperlySetsParents() {
        let brk = BreakStatement()
        let stmt: CompoundStatement = [
            brk
        ]

        #expect(brk.parent === stmt)
    }

    @Test
    func isLabelableStatementType() {
        #expect(!Statement.break().isLabelableStatementType)
        #expect(!Statement.continue().isLabelableStatementType)
        #expect(!Statement.compound([]).isLabelableStatementType)
        #expect(!Statement.defer([]).isLabelableStatementType)
        #expect(!Statement.expressions([]).isLabelableStatementType)
        #expect(!Statement.fallthrough.isLabelableStatementType)
        #expect(!Statement.return(.constant(.nil)).isLabelableStatementType)
        #expect(!Statement.unknown(UnknownASTContext(context: "")).isLabelableStatementType)
        #expect(!Statement.variableDeclarations([]).isLabelableStatementType)

        #expect(Statement.do([]).isLabelableStatementType)
        #expect(Statement.repeatWhile(.constant(true), body: []).isLabelableStatementType)
        #expect(
            Statement.for(.expression(.constant(true)), .constant(true), body: [])
                .isLabelableStatementType
        )
        #expect(Statement.if(.constant(true), body: [], else: nil).isLabelableStatementType)
        #expect(
            Statement.switch(.constant(true), cases: [], default: nil).isLabelableStatementType
        )
        #expect(Statement.while(.constant(true), body: []).isLabelableStatementType)
    }
}
