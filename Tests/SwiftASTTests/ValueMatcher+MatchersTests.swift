import SwiftAST
import Testing

struct ValueMatcher_MatchersTests {
    @Test
    func not() {
        let rule = SwiftAST.not(SwiftAST.equals(1))

        #expect(rule.evaluate(0))
        #expect(!rule.evaluate(1))
    }

    @Test
    func notOnMatcher() {
        let rule = SwiftAST.not(ValueMatcher().match(SwiftAST.equals(1)))

        #expect(rule.matches(0))
        #expect(!rule.matches(1))
    }

    @Test
    func notOperator() {
        let rule = !ValueMatcher().match(SwiftAST.equals(1))

        #expect(rule.matches(0))
        #expect(!rule.matches(1))
    }

    @Test
    func notOperatorOnMatchRule() {
        let rule = !MatchRule<Int>.equals(1)

        #expect(rule.evaluate(0))
        #expect(!rule.evaluate(1))
    }

    @Test
    func equals() {
        switch SwiftAST.equals(1) {
        case .equals(1):
            // Success!
            break
        default:
            Issue.record("Expected `equals` to produce a MatchRule.equals case")
        }
    }

    @Test
    func equalsExecute() {
        let sut = ValueMatcher().match(SwiftAST.equals(1))

        #expect(sut.matches(1))
        #expect(!sut.matches(2))
    }

    @Test
    func equalsWithNonNilOptional() {
        let sut = ValueMatcher<Int>().match(SwiftAST.equals(1 as Int?))

        #expect(sut.matches(1))
        #expect(!sut.matches(2))
    }

    @Test
    func equalsNil() {
        let sut = ValueMatcher<Int>().match(SwiftAST.equals(nil))

        #expect(!sut.matches(0))
    }

    @Test
    func lazyEquals() {
        switch SwiftAST.lazyEquals(1) {
        case .lazyEquals:
            // Success!
            break
        default:
            Issue.record("Expected `lazyEquals` to produce a MatchRule.lazyEquals case")
        }
    }

    @Test
    func lazyEqualsExecute() {
        let sut = ValueMatcher().match(SwiftAST.lazyEquals(1))

        #expect(sut.matches(1))
        #expect(!sut.matches(2))
    }

    @Test
    func lazyEqualsWithNonNilOptional() {
        let sut = ValueMatcher<Int>().match(SwiftAST.lazyEquals(1 as Int?))

        #expect(sut.matches(1))
        #expect(!sut.matches(2))
    }

    @Test
    func lazyEqualsNil() {
        let sut = ValueMatcher<Int>().match(SwiftAST.lazyEquals(nil))

        #expect(!sut.matches(0))
    }

    @Test
    func lazyEqualsOnlyExecutesWhenMatching() {
        var didGet = false
        var value: Int {
            didGet = true
            return 1
        }

        let sut = ValueMatcher<Int>().match(.equals(1)).match(SwiftAST.lazyEquals(value))

        _ = sut.matches(1)

        #expect(didGet)
    }

    @Test
    func lazyEqualsDoesNotExecuteWhenPreviousMatchingFails() {
        var didGet = false
        var value: Int {
            didGet = true
            return 1
        }

        let sut = ValueMatcher<Int>().match(.equals(1)).match(SwiftAST.lazyEquals(value))

        _ = sut.matches(0)

        #expect(!didGet)
    }

    @Test
    func isNil() {
        let sut = ValueMatcher<Int?>().match(if: SwiftAST.isNil())

        #expect(sut.matches(nil))
        #expect(!sut.matches(0))
    }

    @Test
    func hasCount() {
        let sut = ValueMatcher<[Int]>().match(if: SwiftAST.hasCount(2))

        #expect(sut.matches([1, 2]))
        #expect(!sut.matches([]))
        #expect(!sut.matches([1]))
        #expect(!sut.matches([1, 2, 3]))
    }

    @Test
    func equateValueMatcherToBooleanTrue() {
        let sut = ValueMatcher<Int>().match(1) == true

        #expect(sut.matches(1))
        #expect(!sut.matches(2))
    }

    @Test
    func equateValueMatcherToBooleanFalse() {
        let sut = ValueMatcher<Int>().match(1) == false

        #expect(!sut.matches(1))
        #expect(sut.matches(2))
    }

    @Test
    func collectionHasCount() {
        let sut = ValueMatcher<[Int]>().hasCount(2)

        #expect(!sut.matches([1]))
        #expect(sut.matches([1, 2]))
        #expect(!sut.matches([1, 2, 3]))
    }

    @Test
    func collectionAtIndexRule() {
        let sut =
            ValueMatcher<[Int]>()
            .atIndex(1, rule: .differentThan(1))

        #expect(sut.matches([0, 2]))
        #expect(!sut.matches([0, 1]))
        #expect(!sut.matches([0]))
    }

    @Test
    func collectionAtIndexEquals() {
        let sut =
            ValueMatcher<[Int]>()
            .atIndex(1, equals: 1)

        #expect(sut.matches([0, 1]))
        #expect(!sut.matches([0]))
        #expect(!sut.matches([0, 2]))
    }

    @Test
    func collectionAtIndexMatcher() {
        let sut =
            ValueMatcher<[Int]>()
            .atIndex(1, matcher: ValueMatcher<Int>().match(if: .equals(1)))

        #expect(sut.matches([0, 1]))
        #expect(!sut.matches([0]))
        #expect(!sut.matches([0, 2]))
    }
}
