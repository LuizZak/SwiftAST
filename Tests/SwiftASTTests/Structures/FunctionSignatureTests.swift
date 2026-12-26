import SwiftAST
import Testing

struct FunctionSignatureTests {
    @Test
    func possibleSelectorSignatures() throws {
        let signature1 =
            try FunctionSignature(signatureString: "foo(bar: Int)")
        let signature2 =
            try FunctionSignature(signatureString: "foo(bar: Int, baz: Int = default)")
        let signature3 =
            try FunctionSignature(signatureString: "foo(bar: Int, baz: Int = default, _ zaz: Int)")
        let signature4 =
            try FunctionSignature(
                signatureString: "foo(bar: Int, baz: Int = default, _ zaz: Int = default)"
            )

        #expect(signature1.possibleSelectorSignatures() == [SelectorSignature(isStatic: false, keywords: ["foo", "bar"])])
        #expect(signature2.possibleSelectorSignatures() == [
                SelectorSignature(isStatic: false, keywords: ["foo", "bar"]),
                SelectorSignature(isStatic: false, keywords: ["foo", "bar", "baz"]),
            ])
        #expect(signature3.possibleSelectorSignatures() == [
                SelectorSignature(isStatic: false, keywords: ["foo", "bar", nil]),
                SelectorSignature(isStatic: false, keywords: ["foo", "bar", "baz", nil]),
            ])
        #expect(signature4.possibleSelectorSignatures() == [
                SelectorSignature(isStatic: false, keywords: ["foo", "bar"]),
                SelectorSignature(isStatic: false, keywords: ["foo", "bar", "baz"]),
                SelectorSignature(isStatic: false, keywords: ["foo", "bar", nil]),
                SelectorSignature(isStatic: false, keywords: ["foo", "bar", "baz", nil]),
            ])
    }

    @Test
    func possibleIdentifierSignatures() throws {
        let signature1 =
            try FunctionSignature(signatureString: "foo(bar: Int)")
        let signature2 =
            try FunctionSignature(signatureString: "foo(bar: Int, baz: Int = default)")
        let signature3 =
            try FunctionSignature(signatureString: "foo(bar: Int, baz: Int = default, _ zaz: Int)")
        let signature4 =
            try FunctionSignature(
                signatureString: "foo(bar: Int, baz: Int = default, _ zaz: Int = default)"
            )

        #expect(signature1.possibleIdentifierSignatures() == [FunctionIdentifier(name: "foo", argumentLabels: ["bar"])])
        #expect(signature2.possibleIdentifierSignatures() == [
                FunctionIdentifier(name: "foo", argumentLabels: ["bar"]),
                FunctionIdentifier(name: "foo", argumentLabels: ["bar", "baz"]),
            ])
        #expect(signature3.possibleIdentifierSignatures() == [
                FunctionIdentifier(name: "foo", argumentLabels: ["bar", nil]),
                FunctionIdentifier(name: "foo", argumentLabels: ["bar", "baz", nil]),
            ])
        #expect(signature4.possibleIdentifierSignatures() == [
                FunctionIdentifier(name: "foo", argumentLabels: ["bar"]),
                FunctionIdentifier(name: "foo", argumentLabels: ["bar", "baz"]),
                FunctionIdentifier(name: "foo", argumentLabels: ["bar", nil]),
                FunctionIdentifier(name: "foo", argumentLabels: ["bar", "baz", nil]),
            ])
    }

    @Test
    func asSelector() {
        #expect(FunctionSignature(name: "test", parameters: []).asSelector == SelectorSignature(isStatic: false, keywords: ["test"]))
        #expect(FunctionSignature(name: "test", parameters: [], isStatic: true).asSelector == SelectorSignature(isStatic: true, keywords: ["test"]))
        #expect(FunctionSignature(name: "test", parameters: [.init(label: nil, name: "arg", type: .int)]).asSelector == SelectorSignature(isStatic: false, keywords: ["test", nil]))
        #expect(FunctionSignature(name: "addObserver",
                              parameters: [
                                .init(label: nil, name: "observer", type: .anyObject),
                                .init(label: "forEventType", name: "eventType", type: .string)
                              ]).asSelector == SelectorSignature(isStatic: false, keywords: ["addObserver", nil, "forEventType"]))

        // Tests that if the first label from a function signature is not empty
        // that it is joined with the function name to form a single camelcased
        // method name
        #expect(FunctionSignature(name: "add",
                              parameters: [
                                .init(label: "observer", name: "observer", type: .anyObject),
                                .init(label: "forEventType", name: "eventType", type: .string)
                ]).asSelector == SelectorSignature(isStatic: false, keywords: ["add", "observer", "forEventType"]))
    }
}
