import SwiftAST
import Testing

struct FunctionIdentifierTests {

    @Test
    func identifierDescription() {
        #expect(FunctionIdentifier(name: "function", argumentLabels: []).description == "function()")
        #expect(FunctionIdentifier(name: "function", argumentLabels: [nil]).description == "function(_:)")
        #expect(FunctionIdentifier(name: "function", argumentLabels: ["a"]).description == "function(a:)")
        #expect(FunctionIdentifier(name: "function", argumentLabels: ["a", nil, "b"]).description == "function(a:_:b:)")
    }

}
