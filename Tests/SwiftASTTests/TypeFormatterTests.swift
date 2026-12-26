import SwiftAST
import Testing

struct TypeFormatterTests {
    @Test
    func asStringFunctionSignature() {
        let sig1 = FunctionSignature.init(
            name: "abc",
            parameters: [],
            returnType: .int,
            traits: []
        )

        let sig2 = FunctionSignature(
            name: "abc",
            parameters: [ParameterSignature(label: "a", name: "b", type: .float)],
            returnType: .void,
            traits: []
        )

        let sig3 = FunctionSignature(
            name: "abc",
            parameters: [
                ParameterSignature(label: "a", name: "b", type: .float),
                ParameterSignature(label: "c", name: "c", type: .int),
            ],
            returnType: .void,
            traits: [.static, .throwing]
        )

        #expect("abc() -> Int" == TypeFormatter.asString(signature: sig1, includeName: true))
        #expect("() -> Int" == TypeFormatter.asString(signature: sig1, includeName: false))

        #expect("abc(a b: Float)" == TypeFormatter.asString(signature: sig2, includeName: true))
        #expect("(a b: Float)" == TypeFormatter.asString(signature: sig2, includeName: false))

        #expect("static throwing abc(a b: Float, c: Int)" == TypeFormatter.asString(signature: sig3, includeName: true))
        #expect("static abc(a b: Float, c: Int)" == TypeFormatter.asString(signature: sig3, includeName: true, includeTraits: false))
        #expect("static throwing (a b: Float, c: Int)" == TypeFormatter.asString(signature: sig3, includeName: false))
        #expect("throwing (a b: Float, c: Int)" == TypeFormatter.asString(signature: sig3, includeName: false, includeStatic: false))
        #expect("(a b: Float, c: Int)" == TypeFormatter.asString(signature: sig3, includeName: false, includeTraits: false, includeStatic: false))

        // Test default values for `includeName`
        #expect("() -> Int" == TypeFormatter.asString(signature: sig1))
        #expect("(a b: Float)" == TypeFormatter.asString(signature: sig2))
        #expect("static throwing (a b: Float, c: Int)" == TypeFormatter.asString(signature: sig3))
    }

    @Test
    func asStringSubscriptSignature() {
        let sig1 = SubscriptSignature.init(
            parameters: [.init(name: "i", type: .int)],
            returnType: .int
        )
        let sig2 = SubscriptSignature.init(
            parameters: [.init(name: "i", type: .int)],
            returnType: .int,
            isStatic: true
        )

        #expect("subscript(i: Int) -> Int" == TypeFormatter.asString(signature: sig1, includeSubscriptKeyword: true))
        #expect("(i: Int) -> Int" == TypeFormatter.asString(signature: sig1, includeSubscriptKeyword: false))

        #expect("static subscript(i: Int) -> Int" == TypeFormatter.asString(signature: sig2, includeStatic: true))
        #expect("subscript(i: Int) -> Int" == TypeFormatter.asString(signature: sig2, includeStatic: false))

        // Test default parameters
        #expect("subscript(i: Int) -> Int" == TypeFormatter.asString(signature: sig1))
        #expect("static subscript(i: Int) -> Int" == TypeFormatter.asString(signature: sig2))
    }

    @Test
    func asStringParameterDefaultValue() {
        let parameters = [
            ParameterSignature(label: "label", name: "name", type: .int, defaultValue: .identifier("default"))
        ]
        #expect("(label name: Int = default)" == TypeFormatter.asString(parameters: parameters))
    }
}
