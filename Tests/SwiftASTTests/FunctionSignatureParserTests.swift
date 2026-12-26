import MiniLexer
import SwiftAST
import XCTest

@SyntaxNodeActor
class FunctionSignatureParserTests: XCTestCase {
    func testParseEmptyParameters() async {
        assert(
            string: "()",
            parseInto: []
        )
    }

    func testParseSingleParameter() async {
        assert(
            string: "(arg0: Int)",
            parseInto: [ParameterSignature(name: "arg0", type: .int)]
        )
    }

    func testParseSingleParameterWithLabel() async {
        assert(
            string: "(_ arg0: Int)",
            parseInto: [ParameterSignature(label: nil, name: "arg0", type: .int)]
        )
    }

    func testParseTwoParameters() async {
        assert(
            string: "(_ arg0: Int, arg1: String)",
            parseInto: [
                ParameterSignature(label: nil, name: "arg0", type: .int),
                ParameterSignature(name: "arg1", type: .string),
            ]
        )
    }

    func testParseParameterInout() async {
        assert(
            string: "(_ arg0: inout Int)",
            parseInto: [
                ParameterSignature(label: nil, name: "arg0", type: .int)
            ]
        )
    }

    func testParseParameterAttributes() async {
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

    func testParseParameterAttributesBlockCallingConvention() async {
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

    func testParseParameterAttributesAndInout() async {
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

    func testParseEmptyFunctionSignature() async {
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

    func testFunctionSignatureWithReturn() async {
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

    func testFunctionSignatureWithParameters() async {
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

    func testFunctionSignatureWithThrows() async {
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

    func testFunctionSignatureWithRethrows() async {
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

    func testMutatingFunction() async {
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

    func testParseDefaultValueDefault() async {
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

    func testParseDefaultValueSquareBrackets() async {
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

    func testParseFullSignature() async {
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

    func testExtraneousInputError() async {
        do {
            _ = try FunctionSignatureParser.parseParameters(from: "())")
            XCTFail("Expected to throw error")
        }
        catch {
            XCTAssertEqual("\(error)", "Error: Extraneous input ')'")
        }

        do {
            _ = try FunctionSignatureParser.parseSignature(from: "func())")
            XCTFail("Expected to throw error")
        }
        catch {
            XCTAssertEqual("\(error)", "Error: Extraneous input ')'")
        }
    }

    func testExpectedArgumentNameError() async {
        do {
            _ = try FunctionSignatureParser.parseParameters(from: "(_: Int)")
            XCTFail("Expected to throw error")
        }
        catch {
            XCTAssertEqual("\(error)", "Error: Expected argument name after '_'")
        }
    }

    func testExpectedArgumentAfterComma() async {
        do {
            _ = try FunctionSignatureParser.parseParameters(from: "(arg0: Int, )")
            XCTFail("Expected to throw error")
        }
        catch {
            XCTAssertEqual("\(error)", "Error: Expected argument after ','")
        }
    }

    func testUnexpectedCharacterInArgumentList() async {
        do {
            _ = try FunctionSignatureParser.parseParameters(from: "(=)")
            XCTFail("Expected to throw error")
        }
        catch let lexError as LexerError {
            XCTAssertEqual(
                lexError.description(withOffsetsIn: "(=)"),
                "Error at line 1 column 2: Expected token ')' but found '='"
            )
        }
        catch {
            XCTFail("Wrong error type \(type(of: error))")
        }
    }

    func testInvalidDefaultArgument() async {
        do {
            _ = try FunctionSignatureParser.parseParameters(from: "(a: Int = a)")
            XCTFail("Expected to throw error")
        }
        catch let lexError as LexerError {
            XCTAssertEqual(
                lexError.description(withOffsetsIn: "(a: Int = a)"),
                "Error at line 1 column 10: Default values for arguments must either be 'default' or '[]', found 'a'"
            )
        }
        catch {
            XCTFail("Wrong error type \(type(of: error))")
        }
    }

    func testSubscriptSignature() async {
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
    func assert(string: String, parseInto expected: [ParameterSignature], line: UInt = #line) {
        do {
            let parsed = try FunctionSignatureParser.parseParameters(from: string)

            if parsed != expected {
                XCTFail(
                    """
                    Expected to parse '\(string)' into parameter signature \
                    \(TypeFormatter.asString(parameters: expected)) but received \
                    \(TypeFormatter.asString(parameters: parsed))
                    """,
                    file: #filePath,
                    line: line
                )
            }
        }
        catch {
            XCTFail(
                "Error parsing signature: \(error)",
                file: #filePath,
                line: line
            )
        }
    }

    func assert(string: String, parseInto expected: FunctionSignature, line: UInt = #line) {
        do {
            let parsed = try FunctionSignatureParser.parseSignature(from: string)

            if parsed != expected {
                XCTFail(
                    """
                    Expected to parse '\(string)' into function signature \
                    \(TypeFormatter.asString(signature: expected)) but received \
                    \(TypeFormatter.asString(signature: parsed))
                    """,
                    file: #filePath,
                    line: line
                )
            }
        }
        catch {
            XCTFail(
                "Error parsing signature: \(error)",
                file: #filePath,
                line: line
            )
        }
    }

    func assert(string: String, parseInto expected: SubscriptSignature, line: UInt = #line) {
        do {
            let parsed = try FunctionSignatureParser.parseSubscriptSignature(from: string)

            if parsed != expected {
                XCTFail(
                    """
                    Expected to parse '\(string)' into function signature \
                    \(TypeFormatter.asString(signature: expected)) but received \
                    \(TypeFormatter.asString(signature: parsed))
                    """,
                    file: #filePath,
                    line: line
                )
            }
        }
        catch {
            XCTFail(
                "Error parsing signature: \(error)",
                file: #filePath,
                line: line
            )
        }
    }
}
