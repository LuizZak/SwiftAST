import MiniLexer
import SwiftAST
import Testing

struct FunctionSignatureParserTests {
    @Test
    func parseEmptyParameters() {
        assert(
            string: "()",
            parseInto: []
        )
    }

    @Test
    func parseSingleParameter() {
        assert(
            string: "(arg0: Int)",
            parseInto: [ParameterSignature(name: "arg0", type: .int)]
        )
    }

    @Test
    func parseSingleParameterWithLabel() {
        assert(
            string: "(_ arg0: Int)",
            parseInto: [ParameterSignature(label: nil, name: "arg0", type: .int)]
        )
    }

    @Test
    func parseTwoParameters() {
        assert(
            string: "(_ arg0: Int, arg1: String)",
            parseInto: [
                ParameterSignature(label: nil, name: "arg0", type: .int),
                ParameterSignature(name: "arg1", type: .string),
            ]
        )
    }

    @Test
    func parseParameterInout() {
        assert(
            string: "(_ arg0: inout Int)",
            parseInto: [
                ParameterSignature(label: nil, name: "arg0", type: .int)
            ]
        )
    }

    @Test
    func parseParameterAttributes() {
        assert(
            string: "(_ arg0: @escaping () -> Void)",
            parseInto: [
                ParameterSignature(
                    label: nil,
                    name: "arg0",
                    type: .block(
                        returnType: .void,
                        attributes: [.escaping]
                    )
                )
            ]
        )

        assert(
            string: "(_ arg0: @autoclosure () -> Void)",
            parseInto: [
                ParameterSignature(
                    label: nil,
                    name: "arg0",
                    type: .block(
                        returnType: .void,
                        attributes: [.autoclosure]
                    )
                )
            ]
        )

        assert(
            string: "(_ arg0: @autoclosure @escaping () -> Void)",
            parseInto: [
                ParameterSignature(
                    label: nil,
                    name: "arg0",
                    type: .block(
                        returnType: .void,
                        attributes: [.autoclosure, .escaping]
                    )
                )
            ]
        )
    }

    @Test
    func parseParameterAttributesBlockCallingConvention() {
        assert(
            string: "(_ arg0: @convention(c) () -> Void)",
            parseInto: [
                ParameterSignature(
                    label: nil,
                    name: "arg0",
                    type: .block(
                        returnType: .void,
                        attributes: [.convention(.c)]
                    )
                )
            ]
        )

        assert(
            string: "(_ arg0: @convention(block) () -> Void)",
            parseInto: [
                ParameterSignature(
                    label: nil,
                    name: "arg0",
                    type: .block(
                        returnType: .void,
                        attributes: [.convention(.block)]
                    )
                )
            ]
        )

        assert(
            string: "(_ arg0: @convention(swift) () -> Void)",
            parseInto: [
                ParameterSignature(
                    label: nil,
                    name: "arg0",
                    type: .swiftBlock(returnType: .void)
                )
            ]
        )
    }

    @Test
    func parseParameterAttributesAndInout() {
        assert(
            string: "(_ arg0: @escaping inout () -> Void)",
            parseInto: [
                ParameterSignature(
                    label: nil,
                    name: "arg0",
                    type: .block(
                        returnType: .void,
                        attributes: [.escaping]
                    )
                )
            ]
        )
    }

    @Test
    func parseEmptyFunctionSignature() {
        assert(
            string: "function()",
            parseInto: FunctionSignature(
                name: "function",
                parameters: [],
                returnType: .void,
                isStatic: false
            )
        )
    }

    @Test
    func functionSignatureWithReturn() {
        assert(
            string: "function() -> Int",
            parseInto: FunctionSignature(
                name: "function",
                parameters: [],
                returnType: .int,
                isStatic: false
            )
        )
    }

    @Test
    func functionSignatureWithParameters() {
        assert(
            string: "function(_ int: Int)",
            parseInto: FunctionSignature(
                name: "function",
                parameters: [
                    ParameterSignature(label: nil, name: "int", type: .int)
                ],
                returnType: .void,
                isStatic: false
            )
        )
        assert(
            string: "function(_ int: Int) -> Double",
            parseInto: FunctionSignature(
                name: "function",
                parameters: [
                    ParameterSignature(label: nil, name: "int", type: .int)
                ],
                returnType: .double,
                isStatic: false
            )
        )
    }

    @Test
    func functionSignatureWithThrows() {
        assert(
            string: "function() throws",
            parseInto: FunctionSignature(
                name: "function",
                parameters: [],
                returnType: .void,
                isStatic: false
            )
        )
        assert(
            string: "function() throws -> Int",
            parseInto: FunctionSignature(
                name: "function",
                parameters: [],
                returnType: .int,
                isStatic: false
            )
        )
    }

    @Test
    func functionSignatureWithRethrows() {
        assert(
            string: "function() rethrows",
            parseInto: FunctionSignature(
                name: "function",
                parameters: [],
                returnType: .void,
                isStatic: false
            )
        )
        assert(
            string: "function() rethrows -> Int",
            parseInto: FunctionSignature(
                name: "function",
                parameters: [],
                returnType: .int,
                isStatic: false
            )
        )
    }

    @Test
    func mutatingFunction() {
        assert(
            string: "mutating function()",
            parseInto: FunctionSignature(
                name: "function",
                parameters: [],
                returnType: .void,
                isStatic: false,
                isMutating: true
            )
        )
    }

    @Test
    func parseDefaultValueDefault() {
        assert(
            string: "function(a: Int = default)",
            parseInto: FunctionSignature(
                name: "function",
                parameters: [
                    ParameterSignature(name: "a", type: .int, defaultValue: .identifier("default"))
                ],
                returnType: .void,
                isStatic: false
            )
        )
    }

    @Test
    func parseDefaultValueSquareBrackets() {
        assert(
            string: "function(a: Options = [])",
            parseInto: FunctionSignature(
                name: "function",
                parameters: [
                    ParameterSignature(name: "a", type: "Options", defaultValue: .identifier("default"))
                ],
                returnType: .void,
                isStatic: false
            )
        )
    }

    @Test
    func parseFullSignature() {
        assert(
            string:
                "dateByAddingUnit(_ component: Calendar.Component, value: Int, toDate date: Date, options: NSCalendarOptions) -> Date?",
            parseInto: FunctionSignature(
                name: "dateByAddingUnit",
                parameters: [
                    ParameterSignature(
                        label: nil,
                        name: "component",
                        type: .typeName("Calendar").nested("Component")
                    ),
                    ParameterSignature(name: "value", type: "Int"),
                    ParameterSignature(label: "toDate", name: "date", type: "Date"),
                    ParameterSignature(name: "options", type: "NSCalendarOptions"),
                ],
                returnType: .optional("Date"),
                isStatic: false,
                isMutating: false
            )
        )
    }

    @Test
    func extraneousInputError() {
        do {
            _ = try FunctionSignatureParser.parseParameters(from: "())")
            Issue.record("Expected to throw error")
        }
        catch {
            #expect("\(error)" == "Error: Extraneous input ')'")
        }

        do {
            _ = try FunctionSignatureParser.parseSignature(from: "func())")
            Issue.record("Expected to throw error")
        }
        catch {
            #expect("\(error)" == "Error: Extraneous input ')'")
        }
    }

    @Test
    func expectedArgumentNameError() {
        do {
            _ = try FunctionSignatureParser.parseParameters(from: "(_: Int)")
            Issue.record("Expected to throw error")
        }
        catch {
            #expect("\(error)" == "Error: Expected argument name after '_'")
        }
    }

    @Test
    func expectedArgumentAfterComma() {
        do {
            _ = try FunctionSignatureParser.parseParameters(from: "(arg0: Int, )")
            Issue.record("Expected to throw error")
        }
        catch {
            #expect("\(error)" == "Error: Expected argument after ','")
        }
    }

    @Test
    func unexpectedCharacterInArgumentList() {
        do {
            _ = try FunctionSignatureParser.parseParameters(from: "(=)")
            Issue.record("Expected to throw error")
        }
        catch let lexError as LexerError {
            #expect(lexError.description(withOffsetsIn: "(=)") == "Error at line 1 column 2: Expected token ')' but found '='")
        }
        catch {
            Issue.record("Wrong error type \(type(of: error))")
        }
    }

    @Test
    func invalidDefaultArgument() {
        do {
            _ = try FunctionSignatureParser.parseParameters(from: "(a: Int = a)")
            Issue.record("Expected to throw error")
        }
        catch let lexError as LexerError {
            #expect(lexError.description(withOffsetsIn: "(a: Int = a)") == "Error at line 1 column 10: Default values for arguments must either be 'default' or '[]', found 'a'")
        }
        catch {
            Issue.record("Wrong error type \(type(of: error))")
        }
    }

    @Test
    func subscriptSignature() {
        assert(
            string: "subscript(_ int: Int) -> Double",
            parseInto: SubscriptSignature(
                parameters: [
                    ParameterSignature(label: nil, name: "int", type: .int)
                ],
                returnType: .double,
                isStatic: false
            )
        )
    }
}

extension FunctionSignatureParserTests {
    func assert(string: String, parseInto expected: [ParameterSignature], sourceLocation: SourceLocation = #_sourceLocation) {
        do {
            let parsed = try FunctionSignatureParser.parseParameters(from: string)

            if parsed != expected {
                Issue.record(
                    """
                    Expected to parse '\(string)' into parameter signature \
                    \(TypeFormatter.asString(parameters: expected)) but received \
                    \(TypeFormatter.asString(parameters: parsed))
                    """,
                    sourceLocation: sourceLocation
                )
            }
        }
        catch {
            Issue.record(
                "Error parsing signature: \(error)",
                sourceLocation: sourceLocation
            )
        }
    }

    func assert(string: String, parseInto expected: FunctionSignature, sourceLocation: SourceLocation = #_sourceLocation) {
        do {
            let parsed = try FunctionSignatureParser.parseSignature(from: string)

            if parsed != expected {
                Issue.record(
                    """
                    Expected to parse '\(string)' into function signature \
                    \(TypeFormatter.asString(signature: expected)) but received \
                    \(TypeFormatter.asString(signature: parsed))
                    """,
                    sourceLocation: sourceLocation
                )
            }
        }
        catch {
            Issue.record(
                "Error parsing signature: \(error)",
                sourceLocation: sourceLocation
            )
        }
    }

    func assert(string: String, parseInto expected: SubscriptSignature, sourceLocation: SourceLocation = #_sourceLocation) {
        do {
            let parsed = try FunctionSignatureParser.parseSubscriptSignature(from: string)

            if parsed != expected {
                Issue.record(
                    """
                    Expected to parse '\(string)' into function signature \
                    \(TypeFormatter.asString(signature: expected)) but received \
                    \(TypeFormatter.asString(signature: parsed))
                    """,
                    sourceLocation: sourceLocation
                )
            }
        }
        catch {
            Issue.record(
                "Error parsing signature: \(error)",
                sourceLocation: sourceLocation
            )
        }
    }
}
