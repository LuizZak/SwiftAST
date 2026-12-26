import SwiftAST
import Testing

import struct SwiftAST.ValueTransformer

struct ValueTransformerTests {

    @Test
    func transformExpression() {
        let transformer =
            ValueTransformer()
            .decompose()
            .transformIndex(
                index: 0,
                transformer: ValueTransformer()
                    .removingMemberAccess()
                    .validate { $0.resolvedType == .metatype(for: "UIFont") }
            )
            .asFunctionCall(labels: ["name", "size"])
        let exp =
            Expression
            .identifier("UIFont")
            .typed(.metatype(for: "UIFont"))
            .dot("fontWithSize")
            .call([
                .unlabeled(SwiftAST.Expression.constant("Helvetica Neue")),
                .labeled("size", .constant(11)),
            ])

        let result = transformer(transform: exp)

        #expect(result == Expression
                .identifier("UIFont")
                .call([
                    .labeled("name", .constant("Helvetica Neue")),
                    .labeled("size", .constant(11)),
                ]))
    }

    @Test
    func failTransformExpression() {
        let transformer =
            ValueTransformer<SwiftAST.Expression, SwiftAST.Expression>()
            .decompose()
            .transformIndex(
                index: 0,
                transformer: ValueTransformer()
                    .removingMemberAccess()
                    .validate { $0.resolvedType == .metatype(for: "UIFont") }
            )
            .asFunctionCall(labels: ["name", "size"])

        // Incorrect type (validate closure)
        #expect(transformer(
                transform:
                    Expression
                    .identifier("UIFont")
                    .typed("SomeOtherType")
                    .dot("fontWithSize")
                    .call([
                        .unlabeled(Expression.constant("Helvetica Neue")),
                        .labeled("size", .constant(11)),
                        .labeled("weight", .constant("UIFontWeightBold")),
                    ])
            ) == nil)

        // Missing method member access
        #expect(transformer.transform(
                value:
                    Expression
                    .identifier("UIFont")
                    .typed(.metatype(for: "UIFont"))
                    .call([
                        .unlabeled(Expression.constant("Helvetica Neue")),
                        .labeled("size", .constant(11)),
                    ])
            ) == nil)

        // Too many parameters
        #expect(transformer.transform(
                value:
                    Expression
                    .identifier("UIFont")
                    .typed(.metatype(for: "UIFont"))
                    .dot("fontWithSize")
                    .call([
                        .unlabeled(Expression.constant("Helvetica Neue")),
                        .labeled("size", .constant(11)),
                        .labeled("weight", .constant("UIFontWeightBold")),
                    ])
            ) == nil)

        // Too few parameters
        #expect(transformer.transform(
                value:
                    Expression
                    .identifier("UIFont")
                    .typed("TypeName")
                    .dot("fontWithSize")
                    .call()
            ) == nil)
    }

    @Test
    func validate() {
        let transformer =
            ValueTransformer<Int, String>(keyPath: \.description)
            .validate { $0 != "2" }

        #expect(transformer(transform: 0) == "0")
        #expect(transformer(transform: 1) == "1")
        #expect(transformer(transform: 2) == nil)
    }

    @Test
    func debugTransform() {
        #sourceLocation(file:"test.swift",line:1)
        let transformer =
            ValueTransformer<Int, String>(keyPath: \.description)
        #sourceLocation()

        let printer = TestDebugPrinter()

        _ = transformer.debugTransform(value: 1, printer.print)

        #expect(printer.string() == """
            Invoking transformer from test.swift:2 with 1...
            Transformation succeeded with 1
            """)
    }

    @Test
    func debugTransformNested() {
        #sourceLocation(file:"test.swift",line:1)
        let transformer =
            ValueTransformer<Int, String>(keyPath: \.description)
            .transforming { (value: String) -> Int in
                value.count
            }
        #sourceLocation()

        let printer = TestDebugPrinter()

        _ = transformer.debugTransform(value: 2, printer.print)



        #expect(printer.string() == """
            Invoking transformer from test.swift:3 with 2...
            Invoking transformer from test.swift:2 with 2...
            Transformation succeeded with 2
            Transformation succeeded with 1
            """)
    }

    @Test
    func debugTransformFailedTransformation() {
        #sourceLocation(file:"test.swift",line:1)
        let transformer =
            ValueTransformer<Int, String>(keyPath: \.description)
            .validate { (value: String) -> Bool in
                return value.count > 3
            }
            .transforming { (value: String) -> Int in
                value.count
            }
        #sourceLocation()

        let printer = TestDebugPrinter()

        _ = transformer.debugTransform(value: 1, printer.print)

        #expect(printer.string() == """
            Invoking transformer from test.swift:6 with 1...
            Invoking transformer from test.swift:3 with 1...
            Transformation from test.swift:3 failed: Transformer returned nil
            """)
    }

    @Test
    func debugTransformFailedMiddleTransformation() {
        #sourceLocation(file:"test.swift",line:1)
        let transformer =
            ValueTransformer<Int, String>(keyPath: \.description)
            .validate { (value: String) -> Bool in
                return value.count > 3
            }
            .transforming { (value: String) -> String? in
                return value == "4" ? nil : value
            }
            .transforming { (value: String) -> Int in
                value.count
            }
        #sourceLocation()

        let printer = TestDebugPrinter()

        _ = transformer.debugTransform(value: 4, printer.print)

        #expect(printer.string() == """
            Invoking transformer from test.swift:9 with 4...
            Invoking transformer from test.swift:6 with 4...
            Invoking transformer from test.swift:3 with 4...
            Transformation from test.swift:3 failed: Transformer returned nil
            """)
    }

    @Test
    func debugTransformFailValidationResult() {
        #sourceLocation(file:"test.swift",line:1)
        let transformer =
            ValueTransformer<Int, String>(keyPath: \.description)
            .validateResult { (value: String) in
                if value.count > 3 {
                    return .success(value: value)
                }

                return .failure(message: "value.count (\(value.count)) <= 3")
            }
            .transforming { (value: String) -> Int in
                value.count
            }
        #sourceLocation()

        let printer = TestDebugPrinter()

        _ = transformer.debugTransform(value: 1, printer.print)

        #expect(printer.string() == """
            Invoking transformer from test.swift:10 with 1...
            Invoking transformer from test.swift:3 with 1...
            Transformation from test.swift:3 failed: Validation failed: value.count (1) <= 3
            """)
    }

    @Test
    func debugTransformComplex() {
        let exp =
            Expression
            .identifier("CGRect").call([
                .labeled("x", .constant(1)),
                .labeled("y", .constant(2)),
                .labeled("width", .constant(3)),
                .labeled("height", .constant(4)),
            ])
            .dot("contains").call([
                Expression
                    .identifier("CGRect")
                    .call([
                        .labeled("x", .constant(1)),
                        .labeled("y", .constant(2)),
                        .labeled("width", .constant(3)),
                        .labeled("height", .constant(4)),
                    ])
            ])

        #sourceLocation(file:"test.swift",line:1)
        let sut = ValueTransformer<PostfixExpression, SwiftAST.Expression>(transformer: { $0 })
            // Flatten expressions (breaks postfix expressions into sub-expressions)
            .decompose()
            .validate { $0.count == 2 }
            // Verify first expression is a member access to the type we expect
            .transformIndex(
                index: 0,
                transformer: ValueTransformer()
                    .validate(
                        matcher: ValueMatcher()
                            .keyPath(\.asPostfix, .isMemberAccess(forMember: ""))
                            .keyPath(\.resolvedType, equals: "Int")
                    )
                    .removingMemberAccess()
                    .validate(
                        matcher: ValueMatcher()
                            .isTyped(.typeName("TypeName"), ignoringNullability: true)
                    )
            )
            // Re-shape it into a binary expression
            .asBinaryExpression(operator: .add)
            .anyExpression()
        #sourceLocation()

        let printer = TestDebugPrinter()

        _ = sut.debugTransform(value: exp, printer.print)

        #expect(printer.string() == """
            Invoking transformer from test.swift:22 with CGRect(x: 1, y: 2, width: 3, height: 4).contains(CGRect(x: 1, y: 2, width: 3, height: 4))...
            Invoking transformer from test.swift:21 with CGRect(x: 1, y: 2, width: 3, height: 4).contains(CGRect(x: 1, y: 2, width: 3, height: 4))...
            Invoking transformer from test.swift:6 with CGRect(x: 1, y: 2, width: 3, height: 4).contains(CGRect(x: 1, y: 2, width: 3, height: 4))...
            Invoking transformer from test.swift:4 with CGRect(x: 1, y: 2, width: 3, height: 4).contains(CGRect(x: 1, y: 2, width: 3, height: 4))...
            Transformation succeeded with [CGRect(x: 1, y: 2, width: 3, height: 4).contains, CGRect(x: 1, y: 2, width: 3, height: 4)]
            Transformation from test.swift:6 failed: Failed to pass matcher at test.swift:9
            """)
    }

    @Test
    func debugTransformMessageIsLazilyEvaluated() {
        var wasInvoked = false
        var message: String {
            wasInvoked = true
            return "message"
        }

        let sut =
            ValueTransformer<Int, String>(keyPath: \.description)
            .transformingResult { value -> TransformResult<String> in
                return .failure(message: message)
            }

        _ = sut(transform: 1)

        #expect(!wasInvoked)
    }
}

private class TestDebugPrinter {
    var output: [String] = []

    func print(_ input: @autoclosure () -> String) {
        output.append(input())
    }

    func string() -> String {
        return output.joined(separator: "\n")
    }
}
