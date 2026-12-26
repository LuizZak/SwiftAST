import SwiftAST
import XCTest

@SyntaxNodeActor
class MemberPostfixTests: XCTestCase {
    func testDescription() async {
        let sut = MemberPostfix(name: "member", genericArguments: nil, argumentNames: nil)
        XCTAssertEqual(sut.description, ".member")
    }

    func testGenericArguments() async {
        let sut = MemberPostfix(name: "member", genericArguments: ["Int", .integerLiteral(10)], argumentNames: nil)
        XCTAssertEqual(sut.description, ".member<Int, 10>")
    }

    func testArgumentNamesEmptyDescription() async {
        let sut = MemberPostfix(name: "member", genericArguments: nil, argumentNames: [])
        XCTAssertEqual(sut.description, ".member()")
    }

    func testArgumentNamesNonEmptyDescription() async {
        let sut = MemberPostfix(name: "member", genericArguments: nil, argumentNames: [.init(identifier: "a"), .init(identifier: "_")])
        XCTAssertEqual(sut.description, ".member(a:_:)")
    }

    func testGenericArgumentsAndArgumentNamesNonEmptyDescription() async {
        let sut = MemberPostfix(name: "member", genericArguments: ["String"], argumentNames: [.init(identifier: "a"), .init(identifier: "_")])
        XCTAssertEqual(sut.description, ".member<String>(a:_:)")
    }

    func testSafeOptionalDescription() async {
        let sut = MemberPostfix(name: "member", genericArguments: nil, argumentNames: nil)
        sut.optionalAccessKind = .safeUnwrap
        XCTAssertEqual(sut.description, "?.member")
    }

    func testForceUnwrapOptionalDescription() async {
        let sut = MemberPostfix(name: "member", genericArguments: nil, argumentNames: nil)
        sut.optionalAccessKind = .forceUnwrap
        XCTAssertEqual(sut.description, "!.member")
    }
}

@SyntaxNodeActor
class SubscriptPostfixTests: XCTestCase {
    func testDescription() async {
        let sut = SubscriptPostfix(expression: .constant(0))
        XCTAssertEqual(sut.description, "[0]")
    }

    func testSafeOptionalDescription() async {
        let sut = SubscriptPostfix(expression: .constant(0))
        sut.optionalAccessKind = .safeUnwrap
        XCTAssertEqual(sut.description, "?[0]")
    }

    func testForceUnwrapOptionalDescription() async {
        let sut = SubscriptPostfix(expression: .constant(0))
        sut.optionalAccessKind = .forceUnwrap
        XCTAssertEqual(sut.description, "![0]")
    }
}

@SyntaxNodeActor
class FunctionCallPostfixTests: XCTestCase {
    func testDescription() async {
        let arguments: [FunctionCallArgument] = [
            .init(label: "foo", expression: .constant(0)),
            .init(label: nil, expression: .constant(1)),
        ]
        let sut = FunctionCallPostfix(arguments: arguments)
        XCTAssertEqual(sut.description, "(foo: 0, 1)")
    }

    func testSafeOptionalDescription() async {
        let arguments: [FunctionCallArgument] = [
            .init(label: "foo", expression: .constant(0)),
            .init(label: nil, expression: .constant(1)),
        ]
        let sut = FunctionCallPostfix(arguments: arguments)
        sut.optionalAccessKind = .safeUnwrap
        XCTAssertEqual(sut.description, "?(foo: 0, 1)")
    }

    func testForceUnwrapOptionalDescription() async {
        let arguments: [FunctionCallArgument] = [
            .init(label: "foo", expression: .constant(0)),
            .init(label: nil, expression: .constant(1)),
        ]
        let sut = FunctionCallPostfix(arguments: arguments)
        sut.optionalAccessKind = .forceUnwrap
        XCTAssertEqual(sut.description, "!(foo: 0, 1)")
    }
}
