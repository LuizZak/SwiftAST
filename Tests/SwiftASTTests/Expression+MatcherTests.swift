import SwiftAST
import Testing

struct Expression_MatcherTests {
    @Test
    func matchIfHasElse() {
        let sut = hasElse()

        #expect(!sut.matches(Expression.if(.identifier("a"), body: [])))
        #expect(sut.matches(Expression.if(.identifier("a"), body: [], else: [])))
        #expect(sut.matches(
            Expression.if(
                .identifier("a"),
                body: [],
                elseIf: .if(.identifier("b"), body: [])
            )
        ))
    }

    @Test
    func matchCall() {
        let matchTypeNew = Expression.matcher(ident("Type").call("new"))

        #expect(matchTypeNew.matches(Expression.identifier("Type").dot("new").call()))
        #expect(!matchTypeNew.matches(Expression.identifier("Type").dot("new")))
        #expect(!matchTypeNew.matches(Expression.identifier("Type").call()))
    }

    @Test
    func matchInvertedPostfix() {
        let sut = Expression.matcher(
            ValueMatcher<PostfixExpression>()
                .inverted { inverted in
                    inverted
                        .atIndex(0, equals: .root(.identifier("test")))
                        .atIndex(
                            2,
                            matcher: .keyPath(\.postfix?.asMember?.name, .differentThan("thing"))
                        )
                }
        ).anyExpression()

        #expect(sut.matches(Expression.identifier("test").dot("abc").dot("thin")))
        #expect(!sut.matches(Expression.constant(0)))
        #expect(!sut.matches(Expression.identifier("test")))
        #expect(!sut.matches(Expression.identifier("test").dot("abc").dot("thing")))
    }

    @Test
    func matchInvertedPostfixPostfixAccess() {
        let sut = Expression.matcher(
            ValueMatcher<PostfixExpression>()
                .inverted { inverted in
                    inverted
                        .atIndex(1, matcher: .isMemberAccess)
                        .atIndex(2, matcher: .isSubscription)
                        .atIndex(3, matcher: .isFunctionCall)
                }
        ).anyExpression()

        // a.b[0]()
        #expect(
            sut.matches(
                Expression.identifier("a").dot("b").sub(.constant(0)).call()
            )
        )
        // a.b
        #expect(
            !sut.matches(
                Expression.identifier("a").dot("b")
            )
        )
        // a[b][0]()
        #expect(
            !sut.matches(
                Expression.identifier("a").sub(.identifier("b")).sub(.constant(0)).call()
            )
        )
        // a.b[0].c
        #expect(
            !sut.matches(
                Expression.identifier("a").sub(.identifier("b")).sub(.constant(0)).dot("c")
            )
        )
    }

    @Test
    func matchPostfixMember() {
        let sut = Expression.matcher(
            ValueMatcher<IdentifierExpression>()
                .dot("b")
        ).anyExpression()

        // a.b
        #expect(
            sut.matches(
                Expression.identifier("a").dot("b")
            )
        )
        // a.b(c:_:)
        #expect(
            !sut.matches(
                Expression.identifier("a").dot("b", argumentNames: ["c", "_"])
            )
        )
        // a.b(c:_:d:)
        #expect(
            !sut.matches(
                Expression.identifier("a").dot("b", argumentNames: ["c", "_", "d"])
            )
        )
        // a.c(c:_:)
        #expect(
            !sut.matches(
                Expression.identifier("a").dot("c", argumentNames: ["c", "_"])
            )
        )
    }

    @Test
    func matchPostfixMemberArgumentNames() {
        let sut = Expression.matcher(
            ValueMatcher<IdentifierExpression>()
                .dot("b", argumentNames: ValueMatcher.equals(to: [.init(identifier: "c"), .init(identifier: "_")]))
        ).anyExpression()

        // a.b(c:_:)
        #expect(
            sut.matches(
                Expression.identifier("a").dot("b", argumentNames: ["c", "_"])
            )
        )
        // a.b(c:_:d:)
        #expect(
            !sut.matches(
                Expression.identifier("a").dot("b", argumentNames: ["c", "_", "d"])
            )
        )
        // a.b
        #expect(
            !sut.matches(
                Expression.identifier("a").dot("b")
            )
        )
        // a.c(c:_:)
        #expect(
            !sut.matches(
                Expression.identifier("a").dot("c", argumentNames: ["c", "_"])
            )
        )
    }

    @Test
    func matchFunctionArgumentIsLabeled() {
        let sut = ValueMatcher<FunctionCallArgument>.isLabeled(as: "label")

        #expect(sut.matches(FunctionCallArgument(label: "label", expression: .identifier("a"))))
        #expect(!sut.matches(FunctionCallArgument(label: nil, expression: .identifier("a"))))
    }

    @Test
    func matchFunctionArgumentIsNotLabeled() {
        let sut = ValueMatcher<FunctionCallArgument>.isNotLabeled

        #expect(!sut.matches(FunctionCallArgument(label: "", expression: .identifier("a"))))
        #expect(!sut.matches(FunctionCallArgument(label: "label", expression: .identifier("a"))))
        #expect(sut.matches(FunctionCallArgument(label: nil, expression: .identifier("a"))))
    }

    @Test
    func matchNilCheck() {
        let exp = Expression.identifier("ident")
        let sut = ValueMatcher<SwiftAST.Expression>.nilCheck(against: exp)

        #expect(sut.matches(exp.binary(op: .unequals, rhs: .constant(.nil))))
        #expect(sut.matches(Expression.constant(.nil).binary(op: .unequals, rhs: exp)))
        #expect(sut.matches(exp))
        #expect(!sut.matches(exp.binary(op: .equals, rhs: .constant(.nil))))
    }

    @Test
    func matchNilCompare() {
        let exp = Expression.identifier("ident")
        let sut = ValueMatcher<SwiftAST.Expression>.nilCompare(against: exp)

        #expect(sut.matches(exp.binary(op: .equals, rhs: .constant(.nil))))
        #expect(sut.matches(Expression.constant(.nil).binary(op: .equals, rhs: exp)))
        #expect(sut.matches(Expression.unary(op: .negate, exp)))
        #expect(!sut.matches(exp.binary(op: .unequals, rhs: .constant(.nil))))
    }
}
