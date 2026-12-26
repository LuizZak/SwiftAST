import SwiftAST
import XCTest

class ValueMatcher_MatchersTests: XCTestCase {
    func testNot() async {
        let rule = not(equals(1))

        XCTAssert(rule.evaluate(0))
        XCTAssertFalse(rule.evaluate(1))
    }

    func testNotOnMatcher() async {
        let rule = not(ValueMatcher().match(equals(1)))

        XCTAssert(rule.matches(0))
        XCTAssertFalse(rule.matches(1))
    }

    func testNotOperator() async {
        let rule = !ValueMatcher().match(equals(1))

        XCTAssert(rule.matches(0))
        XCTAssertFalse(rule.matches(1))
    }

    func testNotOperatorOnMatchRule() async {
        let rule = !MatchRule<Int>.equals(1)

        XCTAssert(rule.evaluate(0))
        XCTAssertFalse(rule.evaluate(1))
    }

    func testEquals() async {
        switch equals(1) {
        case .equals(1):
            // Success!
            break
        default:
            XCTFail("Expected `equals` to produce a MatchRule.equals case")
        }
    }

    func testEqualsExecute() async {
        let sut = ValueMatcher().match(equals(1))

        XCTAssert(sut.matches(1))
        XCTAssertFalse(sut.matches(2))
    }

    func testEqualsWithNonNilOptional() async {
        let sut = ValueMatcher<Int>().match(equals(1 as Int?))

        XCTAssert(sut.matches(1))
        XCTAssertFalse(sut.matches(2))
    }

    func testEqualsNil() async {
        let sut = ValueMatcher<Int>().match(equals(nil))

        XCTAssertFalse(sut.matches(0))
    }

    func testLazyEquals() async {
        switch lazyEquals(1) {
        case .lazyEquals:
            // Success!
            break
        default:
            XCTFail("Expected `lazyEquals` to produce a MatchRule.lazyEquals case")
        }
    }

    func testLazyEqualsExecute() async {
        let sut = ValueMatcher().match(lazyEquals(1))

        XCTAssert(sut.matches(1))
        XCTAssertFalse(sut.matches(2))
    }

    func testLazyEqualsWithNonNilOptional() async {
        let sut = ValueMatcher<Int>().match(lazyEquals(1 as Int?))

        XCTAssert(sut.matches(1))
        XCTAssertFalse(sut.matches(2))
    }

    func testLazyEqualsNil() async {
        let sut = ValueMatcher<Int>().match(lazyEquals(nil))

        XCTAssertFalse(sut.matches(0))
    }

    func testLazyEqualsOnlyExecutesWhenMatching() async {
        var didGet = false
        var value: Int {
            didGet = true
            return 1
        }

        let sut = ValueMatcher<Int>().match(.equals(1)).match(lazyEquals(value))

        _ = sut.matches(1)

        XCTAssert(didGet)
    }

    func testLazyEqualsDoesNotExecuteWhenPreviousMatchingFails() async {
        var didGet = false
        var value: Int {
            didGet = true
            return 1
        }

        let sut = ValueMatcher<Int>().match(.equals(1)).match(lazyEquals(value))

        _ = sut.matches(0)

        XCTAssertFalse(didGet)
    }

    func testIsNil() async {
        let sut = ValueMatcher<Int?>().match(if: isNil())

        XCTAssert(sut.matches(nil))
        XCTAssertFalse(sut.matches(0))
    }

    func testHasCount() async {
        let sut = ValueMatcher<[Int]>().match(if: hasCount(2))

        XCTAssert(sut.matches([1, 2]))
        XCTAssertFalse(sut.matches([]))
        XCTAssertFalse(sut.matches([1]))
        XCTAssertFalse(sut.matches([1, 2, 3]))
    }

    func testEquateValueMatcherToBooleanTrue() async {
        let sut = ValueMatcher<Int>().match(1) == true

        XCTAssert(sut.matches(1))
        XCTAssertFalse(sut.matches(2))
    }

    func testEquateValueMatcherToBooleanFalse() async {
        let sut = ValueMatcher<Int>().match(1) == false

        XCTAssertFalse(sut.matches(1))
        XCTAssert(sut.matches(2))
    }

    func testCollectionHasCount() async {
        let sut = ValueMatcher<[Int]>().hasCount(2)

        XCTAssertFalse(sut.matches([1]))
        XCTAssert(sut.matches([1, 2]))
        XCTAssertFalse(sut.matches([1, 2, 3]))
    }

    func testCollectionAtIndexRule() async {
        let sut =
            ValueMatcher<[Int]>()
            .atIndex(1, rule: .differentThan(1))

        XCTAssert(sut.matches([0, 2]))
        XCTAssertFalse(sut.matches([0, 1]))
        XCTAssertFalse(sut.matches([0]))
    }

    func testCollectionAtIndexEquals() async {
        let sut =
            ValueMatcher<[Int]>()
            .atIndex(1, equals: 1)

        XCTAssert(sut.matches([0, 1]))
        XCTAssertFalse(sut.matches([0]))
        XCTAssertFalse(sut.matches([0, 2]))
    }

    func testCollectionAtIndexMatcher() async {
        let sut =
            ValueMatcher<[Int]>()
            .atIndex(1, matcher: ValueMatcher<Int>().match(if: .equals(1)))

        XCTAssert(sut.matches([0, 1]))
        XCTAssertFalse(sut.matches([0]))
        XCTAssertFalse(sut.matches([0, 2]))
    }
}
