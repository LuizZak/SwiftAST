import SwiftAST
import Testing

struct ValueMatcherTests {

    @Test
    func matchKeypath() {
        let sut =
            ValueMatcher<TestNodeWithField>()
            .keyPath(\.field, equals: 0)
        let testNode = TestNodeWithField(field: 0)

        #expect(sut.matches(testNode))
        #expect(testNode.didGetField)
    }

    @Test
    func matchKeypathFalse() {
        let sut =
            ValueMatcher<TestNodeWithField>()
            .keyPath(\.field, equals: 0)
        let testNode = TestNodeWithField(field: 1)

        #expect(!sut.matches(testNode))
    }

    @Test
    func matchKeypathInvokesGetter() {
        let sut =
            ValueMatcher<TestNodeWithField>()
            .keyPath(\.field, equals: 0)
        let testNode = TestNodeWithField(field: 0)

        #expect(sut.matches(testNode))
        #expect(testNode.didGetField)
    }

    @Test
    func matchWithMatcher() {
        let sut =
            ValueMatcher<TestNodeWithField>()
            .keyPath(\.field, ValueMatcher<Int>().match(.equals(1)))

        #expect(sut.matches(TestNodeWithField(field: 1)))
        #expect(!sut.matches(TestNodeWithField(field: 0)))
    }

    @Test
    func matcherWithTwoKeypaths() {
        let sut = ValueMatcher<TestNode>()
            .keyPath(\.intField, equals: 1)
            .keyPath(\.stringField, equals: "abc")

        #expect(sut.matches(TestNode(intField: 1, stringField: "abc")))
        #expect(!sut.matches(TestNode(intField: 0, stringField: "")))
        #expect(!sut.matches(TestNode(intField: 1, stringField: "")))
        #expect(!sut.matches(TestNode(intField: 0, stringField: "abc")))
    }

    @Test
    func matchAST() {
        let sut = ValueMatcher<SwiftAST.Expression>()
            .keyPath(\.asBinary?.lhs.asConstant?.constant, equals: .int(0, .decimal))

        #expect(sut.matches(Expression.constant(0).binary(op: .add, rhs: .constant(0))))
        #expect(!sut.matches(Expression.constant(1).binary(op: .add, rhs: .constant(0))))
    }

    @Test
    func matchSelf() {
        let sut = ValueMatcher<Int>().match(.equals(0))

        #expect(sut.matches(0))
        #expect(!sut.matches(1))
    }

    @Test
    func matchRuleEquals() {
        #expect(MatchRule<Int>.equals(1).evaluate(1))
        #expect(!MatchRule<Int>.equals(1).evaluate(2))
    }

    @Test
    func matchRuleDifferentThan() {
        #expect(!MatchRule<Int>.differentThan(1).evaluate(1))
        #expect(MatchRule<Int>.differentThan(1).evaluate(2))
    }

    @Test
    func matchRuleClosure() {
        #expect(MatchRule<Int>.closure({ _ in true }).evaluate(1))
        #expect(!MatchRule<Int>.closure({ _ in false }).evaluate(1))
    }

    @Test
    func matchRuleType() {
        #expect(
            MatchRule<SwiftAST.Expression>.isType(ConstantExpression.self).evaluate(
                ConstantExpression(integerLiteral: 0)
            )
        )
        #expect(
            !MatchRule<SwiftAST.Expression>.isType(ConstantExpression.self).evaluate(
                IdentifierExpression(identifier: "")
            )
        )
    }

    @Test
    func matchRuleAny() {
        #expect(MatchRule<String>.any.evaluate("a"))
        #expect(MatchRule<String>.any.evaluate("b"))
    }

    @Test
    func matchRuleNone() {
        #expect(!MatchRule<String>.none.evaluate("a"))
        #expect(!MatchRule<String>.none.evaluate("b"))
    }

    @Test
    func matchRuleAll() {
        #expect(MatchRule<String>.all(["a", .any]).evaluate("a"))
        #expect(!MatchRule<String>.all(["a", .none]).evaluate("a"))
    }

    @Test
    func matchRuleAnyOf() {
        #expect(MatchRule<String>.anyOf([.none, "a"]).evaluate("a"))
        #expect(!MatchRule<String>.anyOf([.none]).evaluate("a"))
    }

    @Test
    func matchRuleAllOperator() {
        let rule: MatchRule<String> = "a" && ("b" && "c")

        switch rule {
        case .all(let r) where r.count == 3:
            if case .equals("a") = r[0],
                case .equals("b") = r[1],
                case .equals("c") = r[2]
            {
                // Success!
                return
            }
        default:
            break
        }

        Issue.record("Expected && to compose into MatchRule.all")
    }

    @Test
    func matchRuleAnyOfOperator() {
        let rule: MatchRule<String> = "a" || ("b" || "c")

        switch rule {
        case .anyOf(let r) where r.count == 3:
            if case .equals("a") = r[0],
                case .equals("b") = r[1],
                case .equals("c") = r[2]
            {
                // Success!
                return
            }
        default:
            break
        }

        Issue.record("Expected && to compose into MatchRule.anyOf")
    }

    @Test
    func matchRuleExtract() {
        let extractor = ValueMatcherExtractor("")

        #expect(MatchRule<String>.extract(.any, extractor).evaluate("abc"))
        #expect(!MatchRule<String>.extract(.none, extractor).evaluate("def"))

        #expect(extractor.value == "abc")
    }

    @Test
    func matchRuleExtractOptional() {
        let instance1 = TestEquatable()
        let instance2 = TestEquatable()

        let extractor = ValueMatcherExtractor<TestEquatable?>()

        #expect(MatchRule<TestEquatable>.extractOptional(.any, extractor).evaluate(instance1))
        #expect(
            !MatchRule<TestEquatable>.extractOptional(.none, extractor).evaluate(instance2)
        )

        #expect(extractor.value === instance1)
        #expect(extractor.value !== instance2)
    }

    @Test
    func matchRuleExtractOperator() {
        let result = ValueMatcherExtractor("")

        let rule = MatchRule<String>.any ->> result

        switch rule {
        case .extract(.any, let extractor):
            extractor.extract("abc")
            #expect(result.value == "abc")
        default:
            Issue.record("Expected ->> to produce `.extract` rule, but produced \(rule) instead.")
        }
    }

    @Test
    func matchRuleExtractOptionalOperator() {
        let output = ValueMatcherExtractor<String?>()

        let rule = MatchRule<String>.any ->> output

        switch rule {
        case .extractOptional(.any, let extractor):
            extractor.extract("abc")
            #expect(output.value == "abc")
        default:
            Issue.record(
                "Expected ->> to produce `.extractOptional` rule, but produced \(rule) instead."
            )
        }
    }

    @Test
    func matchRuleExtractOptionalToNonOptionalOperator() {
        let output = ValueMatcherExtractor(TestEquatable())

        let rule = MatchRule<TestEquatable?>.any ->> output

        switch rule {
        case .closure:
            // Success!
            break
        default:
            Issue.record(
                "Expected ->> to produce `.extractOptional` rule, but produced \(rule) instead."
            )
        }
    }

    @Test
    func bindKeypath() {
        let test = TestNode(intField: 123, stringField: "")
        var output: Int = 0

        let rule =
            ValueMatcher<TestNode>()
            .bind(keyPath: \.intField, to: &output)

        #expect(rule.matches(test))
        #expect(output == 123)
    }

    @Test
    func bindMatch() {
        let output = ValueMatcherExtractor(0)

        let rule =
            ValueMatcher<Int>()
            .bind(to: output)

        #expect(rule.matches(123))
        #expect(output.value == 123)
    }

    @Test
    func createMatcherWithKeypath() {
        let rule =
            ValueMatcher<TestNode>()
            .stringField
            .count == 3

        #expect(rule.matches(TestNode(intField: 123, stringField: "123")))
        #expect(!rule.matches(TestNode(intField: 123, stringField: "")))
    }
}

private class TestNodeWithField: SyntaxNode {

    var didGetField = false

    var _field: Int

    var field: Int {
        didGetField = true
        return _field
    }

    init(field: Int) {
        _field = field
    }
}

private class TestNode: SyntaxNode {

    var intField: Int
    var stringField: String

    init(intField: Int, stringField: String) {
        self.intField = intField
        self.stringField = stringField
    }

}

private final class TestEquatable: Equatable {

    public static func == (lhs: TestEquatable, rhs: TestEquatable) -> Bool {
        return true
    }
}
