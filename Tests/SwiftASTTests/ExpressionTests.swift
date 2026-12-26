import SwiftAST
import Testing

struct ExpressionTests {
    @Test
    func assignParentFunctionCall() {
        let expB = Expression.identifier("b")
        let exp = Expression.identifier("a").call([expB])

        #expect(expB.parent === exp)
    }

    @Test
    func assignParentSubscription() {
        let expB = Expression.identifier("b")
        let exp = Expression.identifier("a").sub(expB)

        #expect(expB.parent === exp)
    }

    @Test
    func assignBlock() {
        let stmt = Statement.break()
        let exp = Expression.block(parameters: [], return: .void, body: [stmt])

        #expect(stmt.parent === exp.body)
        #expect(exp.body.parent === exp)
    }

    @Test
    func assignPostfixOperator() {
        let expB = Expression.identifier("b")
        let exp = Expression.identifier("a").call([expB])

        exp.op = .functionCall(arguments: [.unlabeled(expB)])

        #expect(expB.parent === exp)
    }

    @Test
    func descriptionExpressions() {

        #expect(Expression.identifier("abc").sub(.constant(1)).description == "abc[1]")
        #expect(Expression.identifier("abc").call([
                .labeled("label", .constant(1)), .unlabeled(.constant(true)),
            ]).description == "abc(label: 1, true)")
        #expect(Expression.constant(1).binary(op: .add, rhs: .constant(4)).description == "1 + 4")
    }

    @Test
    func descriptionCasts() {
        #expect(Expression.identifier("abc").casted(to: .string).description == "abc as? String")
        #expect(Expression.identifier("abc").casted(to: .string).dot("count").description == "(abc as? String).count")
    }

    @Test
    func descriptionOptionalAccess() {
        #expect(Expression.identifier("abc").casted(to: .string).optional().dot("count").description == "(abc as? String)?.count")
        #expect(Expression.identifier("abc").casted(to: .string).forceUnwrap().dot("count").description == "(abc as? String)!.count")
    }

    @Test
    func descriptionBinaryOps() {
        #expect((Expression.constant(10) + Expression.constant(11)).description == "10 + 11")
        #expect((Expression.constant(10) - Expression.constant(11)).description == "10 - 11")
        #expect((Expression.constant(10) / Expression.constant(11)).description == "10 / 11")
        #expect((Expression.constant(10) * Expression.constant(11)).description == "10 * 11")
    }

    @Test
    func descriptionNullCoalesce() {
        #expect(Expression.binary(lhs: .identifier("abc"), op: .nullCoalesce, rhs: .identifier("def"))
                .description == "abc ?? def")
    }

    @Test
    func rangeExpressions() {
        #expect(Expression.binary(lhs: .constant(10), op: .closedRange, rhs: .constant(11)).description == "10...11")

        #expect(Expression.binary(lhs: .constant(10), op: .openRange, rhs: .constant(11)).description == "10..<11")
    }

    @Test
    func descriptionConstants() {
        #expect(Expression.constant(.int(1, .decimal)).description == "1")
        #expect(Expression.constant(.float(132.4)).description == "132.4")
        #expect(Expression.constant(.hexadecimal(0xfefe)).description == "0xfefe")
        #expect(Expression.constant(.octal(0o7767)).description == "0o7767")
        #expect(Expression.constant(.string("I'm a string!")).description == #""I\'m a string!""#)
        #expect(Expression.constant(.boolean(true)).description == "true")
        #expect(Expression.constant(.boolean(false)).description == "false")
    }

    @Test
    func constantEquality() {
        #expect(Expression.constant(1) == Expression.constant(1))
        #expect(Expression.constant(1) != Expression.constant(2))
    }

    @Test
    func identifierEquality() {
        #expect(Expression.identifier("a") == Expression.identifier("a"))
        #expect(Expression.identifier("a") != Expression.identifier("<DIFFER>"))
    }

    @Test
    func blockEquality() {
        #expect(Expression.block(
                parameters: [],
                return: .void,
                body: [.expressions([anExpression()])]
            ) == Expression.block(
                parameters: [],
                return: .void,
                body: [.expressions([anExpression()])]
            ))

        #expect(Expression.block(
                parameters: [],
                return: .void,
                body: [.expressions([anExpression()])]
            ) != Expression.block(
                parameters: [],
                return: .void,
                body: [.expressions([anExpression(ident: "<DIFFER>")])]
            ))
    }

    @Test
    func parensEquality() {
        #expect(Expression.parens(anExpression()) == Expression.parens(anExpression()))

        #expect(Expression.parens(anExpression()) != Expression.parens(anExpression(ident: "<DIFFER>")))
    }

    @Test
    func castEquality() {
        #expect(Expression.cast(anExpression(), type: .void) == Expression.cast(anExpression(), type: .void))

        #expect(Expression.cast(anExpression(), type: .void) != Expression.cast(anExpression(ident: "<DIFFER>"), type: .void))
    }

    @Test
    func typeCheckEquality() {
        #expect(Expression.typeCheck(anExpression(), type: .void) == Expression.typeCheck(anExpression(), type: .void))

        #expect(Expression.typeCheck(anExpression(), type: .void) != Expression.typeCheck(anExpression(ident: "<DIFFER>"), type: .void))
    }

    @Test
    func arrayLiteralEquality() {
        #expect(Expression.arrayLiteral([]) == Expression.arrayLiteral([]))

        #expect(Expression.arrayLiteral([]) != Expression.arrayLiteral([anExpression()]))

        #expect(Expression.arrayLiteral([anExpression()]) == Expression.arrayLiteral([anExpression()]))

        #expect(Expression.arrayLiteral([anExpression()]) != Expression.arrayLiteral([anExpression(ident: "<DIFFER>")]))
    }

    @Test
    func dictionaryLiteralEquality() {
        #expect(Expression.dictionaryLiteral([]) == Expression.dictionaryLiteral([]))

        #expect(Expression.dictionaryLiteral([
                ExpressionDictionaryPair(
                    key: anExpression(),
                    value: anExpression(ident: "b")
                )
            ]) == Expression.dictionaryLiteral([
                ExpressionDictionaryPair(
                    key: anExpression(),
                    value: anExpression(ident: "b")
                )
            ]))

        #expect(Expression.dictionaryLiteral([
                ExpressionDictionaryPair(
                    key: anExpression(),
                    value: anExpression(ident: "b")
                )
            ]) != Expression.dictionaryLiteral([
                ExpressionDictionaryPair(
                    key: anExpression(),
                    value: anExpression(ident: "<DIFFER>")
                )
            ]))

        #expect(Expression.dictionaryLiteral([
                ExpressionDictionaryPair(
                    key: anExpression(),
                    value: anExpression(ident: "b")
                )
            ]) != Expression.dictionaryLiteral([
                ExpressionDictionaryPair(
                    key: anExpression(ident: "<DIFFER>"),
                    value: anExpression(ident: "b")
                )
            ]))

        #expect(Expression.dictionaryLiteral([
                ExpressionDictionaryPair(
                    key: anExpression(),
                    value: anExpression(ident: "b")
                )
            ]) != Expression.dictionaryLiteral([
                ExpressionDictionaryPair(
                    key: anExpression(ident: "<DIFFER>"),
                    value: anExpression(ident: "<DIFFER>")
                )
            ]))

        #expect(Expression.dictionaryLiteral([]) != Expression.dictionaryLiteral([
                ExpressionDictionaryPair(
                    key: anExpression(),
                    value: anExpression(ident: "b")
                )
            ]))
    }

    @Test
    func binaryEquality() {
        #expect(Expression.binary(
                lhs: anExpression(),
                op: .equals,
                rhs: anExpression(ident: "b")
            ) == Expression.binary(
                lhs: anExpression(),
                op: .equals,
                rhs: anExpression(ident: "b")
            ))

        // `lhs` not equal
        #expect(Expression.binary(
                lhs: anExpression(ident: "<DIFFER>"),
                op: .equals,
                rhs: anExpression(ident: "b")
            ) != Expression.binary(
                lhs: anExpression(),
                op: .equals,
                rhs: anExpression(ident: "b")
            ))

        // `op` not equal
        #expect(Expression.binary(
                lhs: anExpression(),
                op: .add,
                rhs: anExpression(ident: "b")
            ) != Expression.binary(
                lhs: anExpression(),
                op: .subtract,
                rhs: anExpression(ident: "b")
            ))

        // `rhs` not equal
        #expect(Expression.binary(
                lhs: anExpression(),
                op: .equals,
                rhs: anExpression(ident: "b")
            ) != Expression.binary(
                lhs: anExpression(ident: "<DIFFER>"),
                op: .equals,
                rhs: anExpression(ident: "b")
            ))
    }

    @Test
    func ternaryEquality() {
        #expect(Expression.ternary(
                anExpression(),
                true: anExpression(ident: "b"),
                false: anExpression(ident: "c")
            ) == Expression.ternary(
                anExpression(),
                true: anExpression(ident: "b"),
                false: anExpression(ident: "c")
            ))

        // `expression` is not equal
        #expect(Expression.ternary(
                anExpression(ident: "<DIFFER>"),
                true: anExpression(ident: "b"),
                false: anExpression(ident: "c")
            ) != Expression.ternary(
                anExpression(),
                true: anExpression(ident: "b"),
                false: anExpression(ident: "c")
            ))

        // `true` is not equal
        #expect(Expression.ternary(
                anExpression(),
                true: anExpression(ident: "b"),
                false: anExpression(ident: "c")
            ) != Expression.ternary(
                anExpression(),
                true: anExpression(ident: "<DIFFER>"),
                false: anExpression(ident: "c")
            ))

        // `false` is not equal
        #expect(Expression.ternary(
                anExpression(),
                true: anExpression(ident: "b"),
                false: anExpression(ident: "c")
            ) != Expression.ternary(
                anExpression(),
                true: anExpression(ident: "b"),
                false: anExpression(ident: "<DIFFER>")
            ))
    }

    @Test
    func postfixEquality() {
        // Member
        #expect(Expression.postfix(
                anExpression(),
                .member("a")
            ) == Expression.postfix(
                anExpression(),
                .member("a")
            ))

        // Subscript
        #expect(Expression.postfix(
                anExpression(),
                .subscript(anExpression())
            ) == Expression.postfix(
                anExpression(),
                .subscript(anExpression())
            ))

        // Function call
        #expect(Expression.postfix(
                anExpression(),
                .functionCall(arguments: [
                    .unlabeled(anExpression()),
                    .labeled("a", anExpression()),
                ])
            ) == Expression.postfix(
                anExpression(),
                .functionCall(arguments: [
                    .unlabeled(anExpression()),
                    .labeled("a", anExpression()),
                ])
            ))

        // `.member` is different
        #expect(Expression.postfix(
                anExpression(),
                .member("a")
            ) != Expression.postfix(
                anExpression(),
                .member("<DIFFER>")
            ))

        // `.subscript` is different
        #expect(Expression.postfix(
                anExpression(),
                .subscript(anExpression())
            ) != Expression.postfix(
                anExpression(),
                .subscript(anExpression(ident: "<DIFFER>"))
            ))

        // `.functionCall`'s `.labeled`'s expression is different
        #expect(Expression.postfix(
                anExpression(),
                .functionCall(arguments: [
                    .unlabeled(anExpression()),
                    .labeled("a", anExpression()),
                ])
            ) != Expression.postfix(
                anExpression(),
                .functionCall(arguments: [
                    .unlabeled(anExpression()),
                    .labeled("a", anExpression(ident: "<DIFFER>")),
                ])
            ))

        // `.functionCall`'s `.labeled`'s label is different
        #expect(Expression.postfix(
                anExpression(),
                .functionCall(arguments: [
                    .unlabeled(anExpression()),
                    .labeled("a", anExpression()),
                ])
            ) != Expression.postfix(
                anExpression(),
                .functionCall(arguments: [
                    .unlabeled(anExpression()),
                    .labeled("<DIFFER>", anExpression()),
                ])
            ))

        // `.functionCall`'s `.unlabeled`'s expression is different
        #expect(Expression.postfix(
                anExpression(),
                .functionCall(arguments: [
                    .unlabeled(anExpression(ident: "<DIFFER>")),
                    .labeled("a", anExpression()),
                ])
            ) != Expression.postfix(
                anExpression(),
                .functionCall(arguments: [
                    .unlabeled(anExpression()),
                    .labeled("a", anExpression()),
                ])
            ))

        // `op` is different
        #expect(Expression.postfix(
                anExpression(),
                .member("a")
            ) != Expression.postfix(
                anExpression(),
                .subscript(anExpression(ident: "<DIFFER>"))
            ))
    }

    @Test
    func unknownEquality() {
        #expect(Expression.unknown(UnknownASTContext(context: "")) == Expression.unknown(UnknownASTContext(context: "1")))
    }

    @Test
    func unwrappingParens() {
        #expect(Expression.constant(1).unwrappingParens == Expression.constant(1))

        #expect(Expression.parens(Expression.constant(1)).unwrappingParens == Expression.constant(1))

        #expect(Expression.parens(Expression.parens(Expression.constant(1))).unwrappingParens == Expression.constant(1))
    }

    @Test
    func literalExpressionKind() {
        #expect(Expression.constant(1).literalExpressionKind == .integer)
        #expect(Expression.constant(1.0).literalExpressionKind == .float)
        #expect(Expression.constant("abc").literalExpressionKind == .string)
        #expect(Expression.constant(true).literalExpressionKind == .boolean)
        #expect(Expression.constant(.nil).literalExpressionKind == .nil)
        #expect(Expression.constant(.rawConstant("123")).literalExpressionKind == nil)
    }

    @Test
    func literalExpressionKindIsNilForAllNonLiteralExpressions() {
        #expect(Expression.arrayLiteral([]).literalExpressionKind == nil)
        #expect(Expression.dictionaryLiteral([]).literalExpressionKind == nil)
        #expect(Expression.assignment(lhs: .constant(0), op: .assign, rhs: .constant(0))
                .literalExpressionKind == nil)
        #expect(Expression.cast(.constant(0), type: .int).literalExpressionKind == nil)
        #expect(Expression.binary(lhs: .constant(0), op: .assign, rhs: .constant(0))
                .literalExpressionKind == nil)
        #expect(Expression.block(body: []).literalExpressionKind == nil)
        #expect(Expression.identifier("abc").literalExpressionKind == nil)
    }

    @Test
    func literalExpressionKindOnParensExpressionTransmitsLiteralKindOfInnerExpression() {
        #expect(Expression.parens(.constant(1)).literalExpressionKind == .integer)
        #expect(Expression.parens(.constant(1.0)).literalExpressionKind == .float)
        #expect(Expression.parens(.constant("abc")).literalExpressionKind == .string)
        #expect(Expression.parens(.constant(true)).literalExpressionKind == .boolean)
        #expect(Expression.parens(.constant(.nil)).literalExpressionKind == .nil)
        #expect(Expression.parens(.constant(.rawConstant("123"))).literalExpressionKind == nil)
    }

    @Test
    func literalExpressionKindOnUnaryExpressionTransmitsLiteralKindOfInnerExpression() {
        #expect(Expression.unary(op: .add, .constant(1)).literalExpressionKind == .integer)
        #expect(Expression.unary(op: .add, .constant(1.0)).literalExpressionKind == .float)
        #expect(Expression.unary(op: .add, .constant("abc")).literalExpressionKind == .string)
        #expect(Expression.unary(op: .add, .constant(true)).literalExpressionKind == .boolean)
        #expect(Expression.unary(op: .add, .constant(.nil)).literalExpressionKind == .nil)
        #expect(Expression.unary(op: .add, .constant(.rawConstant("123"))).literalExpressionKind == nil)
    }

    @Test
    func literalExpressionKindOnPrefixExpressionTransmitsLiteralKindOfInnerExpression() {
        #expect(Expression.prefix(op: .add, .constant(1)).literalExpressionKind == .integer)
        #expect(Expression.prefix(op: .add, .constant(1.0)).literalExpressionKind == .float)
        #expect(Expression.prefix(op: .add, .constant("abc")).literalExpressionKind == .string)
        #expect(Expression.prefix(op: .add, .constant(true)).literalExpressionKind == .boolean)
        #expect(Expression.prefix(op: .add, .constant(.nil)).literalExpressionKind == .nil)
        #expect(Expression.prefix(op: .add, .constant(.rawConstant("123"))).literalExpressionKind == nil)
    }

    func anExpression(ident: String = "a") -> SwiftAST.Expression {
        return .identifier(ident)
    }
}
