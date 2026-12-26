import SwiftAST
import Testing

struct MemberPostfixTests {
    @Test
    func description() {
        let sut = MemberPostfix(name: "member", genericArguments: nil, argumentNames: nil)
        #expect(sut.description == ".member")
    }

    @Test
    func genericArguments() {
        let sut = MemberPostfix(name: "member", genericArguments: ["Int", .integerLiteral(10)], argumentNames: nil)
        #expect(sut.description == ".member<Int, 10>")
    }

    @Test
    func argumentNamesEmptyDescription() {
        let sut = MemberPostfix(name: "member", genericArguments: nil, argumentNames: [])
        #expect(sut.description == ".member()")
    }

    @Test
    func argumentNamesNonEmptyDescription() {
        let sut = MemberPostfix(name: "member", genericArguments: nil, argumentNames: [.init(identifier: "a"), .init(identifier: "_")])
        #expect(sut.description == ".member(a:_:)")
    }

    @Test
    func genericArgumentsAndArgumentNamesNonEmptyDescription() {
        let sut = MemberPostfix(name: "member", genericArguments: ["String"], argumentNames: [.init(identifier: "a"), .init(identifier: "_")])
        #expect(sut.description == ".member<String>(a:_:)")
    }

    @Test
    func safeOptionalDescription() {
        let sut = MemberPostfix(name: "member", genericArguments: nil, argumentNames: nil)
        sut.optionalAccessKind = .safeUnwrap
        #expect(sut.description == "?.member")
    }

    @Test
    func forceUnwrapOptionalDescription() {
        let sut = MemberPostfix(name: "member", genericArguments: nil, argumentNames: nil)
        sut.optionalAccessKind = .forceUnwrap
        #expect(sut.description == "!.member")
    }
}

struct SubscriptPostfixTests {
    @Test
    func description() {
        let sut = SubscriptPostfix(expression: .constant(0))
        #expect(sut.description == "[0]")
    }

    @Test
    func safeOptionalDescription() {
        let sut = SubscriptPostfix(expression: .constant(0))
        sut.optionalAccessKind = .safeUnwrap
        #expect(sut.description == "?[0]")
    }

    @Test
    func forceUnwrapOptionalDescription() {
        let sut = SubscriptPostfix(expression: .constant(0))
        sut.optionalAccessKind = .forceUnwrap
        #expect(sut.description == "![0]")
    }
}

struct FunctionCallPostfixTests {
    @Test
    func description() {
        let arguments: [FunctionCallArgument] = [
            .init(label: "foo", expression: .constant(0)),
            .init(label: nil, expression: .constant(1)),
        ]
        let sut = FunctionCallPostfix(arguments: arguments)
        #expect(sut.description == "(foo: 0, 1)")
    }

    @Test
    func safeOptionalDescription() {
        let arguments: [FunctionCallArgument] = [
            .init(label: "foo", expression: .constant(0)),
            .init(label: nil, expression: .constant(1)),
        ]
        let sut = FunctionCallPostfix(arguments: arguments)
        sut.optionalAccessKind = .safeUnwrap
        #expect(sut.description == "?(foo: 0, 1)")
    }

    @Test
    func forceUnwrapOptionalDescription() {
        let arguments: [FunctionCallArgument] = [
            .init(label: "foo", expression: .constant(0)),
            .init(label: nil, expression: .constant(1)),
        ]
        let sut = FunctionCallPostfix(arguments: arguments)
        sut.optionalAccessKind = .forceUnwrap
        #expect(sut.description == "!(foo: 0, 1)")
    }
}
