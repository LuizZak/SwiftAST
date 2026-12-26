import SwiftAST
import Testing

struct SelectorExpressionTests {
    @Test
    func description() {
        #expect(SelectorExpression(
                functionIdentifier: FunctionIdentifier(name: "f", argumentLabels: [nil, "b"])
            ).description == "#selector(f(_:b:))")
        #expect(SelectorExpression(
                type: "T",
                functionIdentifier: FunctionIdentifier(name: "f", argumentLabels: [nil, "b"])
            ).description == "#selector(T.f(_:b:))")
        #expect(SelectorExpression(getter: "p").description == "#selector(getter: p)")
        #expect(SelectorExpression(type: "T", getter: "p").description == "#selector(getter: T.p)")
        #expect(SelectorExpression(setter: "p").description == "#selector(setter: p)")
        #expect(SelectorExpression(type: "T", setter: "p").description == "#selector(setter: T.p)")
    }

    @Test
    func equality() {
        let identifier1 = FunctionIdentifier(name: "f1", argumentLabels: [nil, "b"])
        let identifier2 = FunctionIdentifier(name: "f2", argumentLabels: ["a", "c"])
        let exp1 = SelectorExpression(functionIdentifier: identifier1)
        let exp2 = SelectorExpression(functionIdentifier: identifier1)
        let exp3 = SelectorExpression(functionIdentifier: identifier2)

        #expect(exp1 == exp1)
        #expect(exp1 == exp2)
        #expect(exp2 != exp3)
    }

    @Test
    func inequalityDifferentKinds() {
        let exp1 = SelectorExpression(
            functionIdentifier: FunctionIdentifier(name: "", argumentLabels: [])
        )
        let exp2 = SelectorExpression(
            type: "T",
            functionIdentifier: FunctionIdentifier(name: "", argumentLabels: [])
        )
        let exp3 = SelectorExpression(getter: "p")
        let exp4 = SelectorExpression(type: "T", getter: "p")
        let exp5 = SelectorExpression(setter: "p")
        let exp6 = SelectorExpression(type: "T", setter: "p")

        #expect(exp1 != exp2)
        #expect(exp2 != exp3)
        #expect(exp3 != exp4)
        #expect(exp4 != exp5)
        #expect(exp5 != exp6)
    }
}
