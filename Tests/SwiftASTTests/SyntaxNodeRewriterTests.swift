import SwiftAST
import Testing

struct SyntaxNodeRewriterTests {
    /// Tests that a pass of a bare syntax rewriter doesn't accidentally modifies
    /// the syntax tree when it should otherwise not.
    @Test
    func rewriterKeepsSyntaxTreeEqual() {
        let makeNode: () -> Statement = {
            Statement.compound([
                .if(
                    Expression.identifier("a"),
                    body: [
                        .expressions([
                            Expression.identifier("a").optional().call(),
                            Expression.identifier("a").optional().sub(.identifier("b")),
                        ])
                    ]
                ),
                .while(
                    Expression.identifier("a"),
                    body: [
                        .break()
                    ]
                ),
                .for(
                    .identifier("i"),
                    .arrayLiteral([.constant(1), .constant(2), .constant(3)]),
                    body: [
                        .continue()
                    ]
                ),
            ])
        }

        let sut = SyntaxNodeRewriter()

        #expect(sut.visitStatement(makeNode()) == makeNode())
    }

    /// Tests Postfix.returnType & FunctionCallPostfix.callableSignature metadata
    /// information is kept when traversing a syntax tree  and visiting a function
    /// call postfix node
    @Test
    func rewriterKeepsFunctionCallPostfixInformation() {
        let makeNode: () -> SwiftAST.Expression = {
            Expression
                .identifier("a")
                .optional()
                .call(
                    [.identifier("b")],
                    type: .int,
                    callableSignature: .swiftBlock(returnType: .int, parameters: [.typeName("b")])
                )
        }
        let sut = SyntaxNodeRewriter()

        let result = sut.visitExpression(makeNode())

        #expect(result.asPostfix?.op.optionalAccessKind == .safeUnwrap)
        #expect(result.asPostfix?.functionCall?.returnType == .int)
        #expect(result.asPostfix?.functionCall?.callableSignature == .swiftBlock(returnType: .int, parameters: [.typeName("b")]))
    }

    /// Tests Postfix.returnType metadata information is kept when traversing a
    /// syntax tree and visiting a subscription postfix node
    @Test
    func rewriterKeepsSubscriptInformation() {
        let makeNode: () -> SwiftAST.Expression = {
            Expression.identifier("a").optional().sub(.identifier("b"), type: .int)
        }
        let sut = SyntaxNodeRewriter()

        let result = sut.visitExpression(makeNode())

        #expect(result.asPostfix?.subscription?.returnType == .int)
        #expect(result.asPostfix?.op.optionalAccessKind == .safeUnwrap)
    }

    /// Tests Postfix.returnType metadata information is kept when traversing a
    /// syntax tree and visiting a member access postfix node
    @Test
    func rewriterKeepsMemberInformation() {
        let makeNode: () -> SwiftAST.Expression = {
            Expression.identifier("a").optional().dot("b", type: .int)
        }
        let sut = SyntaxNodeRewriter()

        let result = sut.visitExpression(makeNode())

        #expect(result.asPostfix?.member?.returnType == .int)
        #expect(result.asPostfix?.op.optionalAccessKind == .safeUnwrap)
    }
}
