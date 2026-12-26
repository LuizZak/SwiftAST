import SwiftAST
import XCTest

@SyntaxNodeActor
class SyntaxNodeIteratorTests: XCTestCase {
    func testAssignmentExpression() async {
        assertExpression(
            .assignment(lhs: .identifier("a"), op: .assign, rhs: .identifier("b")),
            iteratesAs: [
                Expression.assignment(lhs: .identifier("a"), op: .assign, rhs: .identifier("b")),
                .identifier("a"),
                .identifier("b"),
            ]
        )
    }

    func testBinaryExpression() async {
        assertExpression(
            .binary(lhs: .identifier("a"), op: .add, rhs: .identifier("b")),
            iteratesAs: [
                Expression.binary(lhs: .identifier("a"), op: .add, rhs: .identifier("b")),
                .identifier("a"),
                .identifier("b"),
            ]
        )
    }

    func testUnary() async {
        assertExpression(
            .unary(op: .negate, .identifier("a")),
            iteratesAs: [
                Expression.unary(op: .negate, .identifier("a")),
                .identifier("a"),
            ]
        )
    }

    func testSizeOf() async {
        assertExpression(
            .sizeof(.identifier("a")),
            iteratesAs: [
                Expression.sizeof(.identifier("a")),
                .identifier("a"),
            ]
        )
    }

    func testPrefix() async {
        assertExpression(
            .prefix(op: .negate, .identifier("a")),
            iteratesAs: [
                Expression.prefix(op: .negate, .identifier("a")),
                .identifier("a"),
            ]
        )
    }

    func testPostfix() async {
        assertExpression(
            .identifier("a").dot("a"),
            iteratesAs: [
                Expression.identifier("a").dot("a"),
                .identifier("a"),
            ]
        )

        // Test iterating into subscript expressions
        assertExpression(
            .identifier("a").sub(.identifier("b")),
            iteratesAs: [
                Expression.identifier("a").sub(.identifier("b")),
                .identifier("a"),
                .identifier("b"),
            ]
        )

        // Test iterating into function call arguments
        assertExpression(
            .identifier("a").call([
                .labeled("label", .identifier("b")),
                .unlabeled(.identifier("c")),
            ]),
            iteratesAs: [
                Expression.identifier("a").call([
                    .labeled("label", .identifier("b")),
                    .unlabeled(.identifier("c")),
                ]),
                .identifier("a"),
                .identifier("b"),
                .identifier("c"),
            ]
        )

        assertExpression(
            .identifier("a").optional().call([.identifier("b")]),
            iteratesAs: [
                Expression.identifier("a").optional().call([.identifier("b")]),
                .identifier("a"),
                .identifier("b"),
            ]
        )
    }

    func testParens() async {
        assertExpression(
            .parens(.identifier("a")),
            iteratesAs: [
                Expression.parens(.identifier("a")),
                .identifier("a"),
            ]
        )
    }

    func testCast() async {
        assertExpression(
            .identifier("a").casted(to: .typeName("B")),
            iteratesAs: [
                Expression.identifier("a").casted(to: .typeName("B")),
                .identifier("a"),
            ]
        )
    }

    func testTypeCheck() async {
        assertExpression(
            .identifier("a").typeCheck(as: .typeName("B")),
            iteratesAs: [
                Expression.identifier("a").typeCheck(as: .typeName("B")),
                .identifier("a"),
            ]
        )
    }

    func testArrayLiteral() async {
        assertExpression(
            .arrayLiteral([.identifier("a"), .identifier("b")]),
            iteratesAs: [
                Expression.arrayLiteral([.identifier("a"), .identifier("b")]),
                .identifier("a"),
                .identifier("b"),
            ]
        )
    }

    func testDictionaryLiteral() async {
        assertExpression(
            .dictionaryLiteral([
                .init(key: .identifier("a"), value: .identifier("b")),
                .init(key: .identifier("c"), value: .identifier("d")),
            ]),
            iteratesAs: [
                Expression.dictionaryLiteral([
                    .init(key: .identifier("a"), value: .identifier("b")),
                    .init(key: .identifier("c"), value: .identifier("d")),
                ]),
                .identifier("a"),
                .identifier("b"),
                .identifier("c"),
                .identifier("d"),
            ]
        )
    }

    func testTernary() async {
        assertExpression(
            .ternary(.identifier("a"), true: .identifier("b"), false: .identifier("c")),
            iteratesAs: [
                Expression.ternary(
                    .identifier("a"),
                    true: .identifier("b"),
                    false: .identifier("c")
                ),
                .identifier("a"),
                .identifier("b"),
                .identifier("c"),
            ]
        )
    }

    func testTuple() async {
        assertExpression(
            .tuple([.identifier("a"), .identifier("b")]),
            iteratesAs: [
                Expression.tuple([.identifier("a"), .identifier("b")]),
                .identifier("a"),
                .identifier("b"),
            ]
        )
    }

    func testSelector() async {
        assertExpression(
            .selector(FunctionIdentifier(name: "f", argumentLabels: [])),
            iteratesAs: [
                Expression.selector(FunctionIdentifier(name: "f", argumentLabels: []))
            ]
        )
    }

    func testTryExpression() async {
        assertExpression(
            .try(.identifier("a")),
            iteratesAs: [
                Expression.try(.identifier("a")),
                Expression.identifier("a"),
            ]
        )
    }

    func testBlockTraversalFalse() async {
        assertExpression(makeBlock(), iteratesAs: [makeBlock()])
    }

    func testBlockTraversalTrue() async {
        assertExpression(
            makeBlock(),
            inspectingBlocks: true,
            iteratesAs: [
                makeBlock(),
                Statement.compound([.expression(.identifier("a"))]),
                Statement.expression(Expression.identifier("a")),
                Expression.identifier("a"),
            ]
        )
    }

    func testGuard() async {
        assertStatement(
            .guard(.constant(true), else: [.do([.break()])]),
            iteratesAs: [
                Statement.guard(.constant(true), else: [.do([.break()])]),
                [
                    .init(expression: .constant(true))
                ] as ConditionalClauses,
                Statement.compound([.do([.break()])]),
                ConditionalClauseElement.init(expression: .constant(true)),
                Statement.do([.break()]),
                Expression.constant(true),
                Statement.compound([.break()]),
                Statement.break(),
            ]
        )
    }

    func testDo() async {
        assertStatement(
            .do([.break(), .continue()]),
            iteratesAs: [
                Statement.do([.break(), .continue()]),
                .compound([.break(), .continue()]),
                .break(),
                .continue(),
            ]
        )
    }

    func testDoCatchBlock() async {
        assertStatement(
            .do([
                .expression(.identifier("a")),
                .expression(.identifier("b")),
            ]).catch([
                .expression(.identifier("c")),
            ]),
            iteratesAs: [
                Statement.do([
                    .expression(.identifier("a")),
                    .expression(.identifier("b")),
                ]).catch([
                    .expression(.identifier("c")),
                ]),
                Statement.compound([
                    .expression(.identifier("a")),
                    .expression(.identifier("b")),
                ]),
                CatchBlock(pattern: nil, body: [
                    .expression(.identifier("c")),
                ]),
                Statement.expression(.identifier("a")),
                Statement.expression(.identifier("b")),
                Statement.compound([
                    .expression(.identifier("c")),
                ]),
                Expression.identifier("a"),
                Expression.identifier("b"),
                Statement.expression(.identifier("c")),
                Expression.identifier("c"),
            ]
        )
    }

    func testWhileStatement() async {
        assertStatement(
            .while(.constant(true), body: [.break(), .continue()]),
            iteratesAs: [
                Statement.while(.constant(true), body: [.break(), .continue()]),
                [
                    .init(expression: .constant(true)),
                ] as ConditionalClauses,
                Statement.compound([
                    .break(),
                    .continue(),
                ]),
                ConditionalClauseElement(expression: .constant(true)),
                Statement.break(),
                Statement.continue(),
                Expression.constant(true),
            ]
        )
    }

    func testWhileStatement_multipleClauses() async {
        let stmt: Statement =
            .while(clauses: [
                .init(pattern: .expression(.identifier("a")), expression: .constant(true)),
                .init(pattern: .expression(.identifier("b")), expression: .constant(false)),
            ], body: [.break(), .continue()])
        assertStatement(
            stmt,
            iteratesAs: [
                stmt,
                [
                    .init(pattern: .expression(.identifier("a")), expression: .constant(true)),
                    .init(pattern: .expression(.identifier("b")), expression: .constant(false)),
                ] as ConditionalClauses,
                Statement.compound([
                    .break(),
                    .continue(),
                ]),
                ConditionalClauseElement(pattern: .expression(.identifier("a")), expression: .constant(true)),
                ConditionalClauseElement(pattern: .expression(.identifier("b")), expression: .constant(false)),
                Statement.break(),
                Statement.continue(),
                Expression.identifier("a"),
                Expression.constant(true),
                Expression.identifier("b"),
                Expression.constant(false),
            ]
        )
    }

    /*
     For loop traversal:

             1          2               3
     for <pattern> in <exp> < { compound statement } >

     1. Loop pattern
     2. Loop expression
     3. Compound loop body

     And then recursively within each one, in breadth-first manner.
     */

    func testForStatementNotInspectingBlocks() async {
        assertStatement(
            .for(
                .expression(makeBlock()),
                makeBlock("b"),
                body: [.expression(.identifier("c"))]
            ),
            inspectingBlocks: false,
            iteratesAs: [
                Statement.for(
                    .expression(makeBlock()),
                    makeBlock("b"),
                    body: [.expression(.identifier("c"))]
                ),
                // Loop pattern
                makeBlock(),

                // Loop expression
                makeBlock("b"),

                // Loop body
                Statement.compound([.expression(.identifier("c"))]),

                // Loop body -> expression statement
                Statement.expression(.identifier("c")),

                // Loop body -> expression statement -> expression
                Expression.identifier("c"),
            ]
        )
    }

    func testForStatementInspectingBlocks() async {
        assertStatement(
            .for(
                .expression(makeBlock("a")),
                makeBlock("b"),
                body: [.expression(.identifier("c"))]
            ),
            inspectingBlocks: true,
            iteratesAs: [
                Statement.for(
                    .expression(makeBlock()),
                    makeBlock("b"),
                    body: [.expression(.identifier("c"))]
                ),
                // Loop pattern
                makeBlock(),
                // Loop expression
                makeBlock("b"),
                // Loop body
                Statement.compound([.expression(.identifier("c"))]),

                // Loop pattern -> block
                Statement.compound([.expression(.identifier("a"))]),
                // Loop expression -> block
                Statement.compound([.expression(.identifier("b"))]),
                // Loop body -> expression statement
                Statement.expression(.identifier("c")),

                // Loop pattern -> block -> expression statement
                Statement.expression(.identifier("a")),
                // Loop expression -> block -> expression statement
                Statement.expression(.identifier("b")),
                // Loop body -> expression statement -> expression
                Expression.identifier("c"),

                // Loop pattern -> block -> expression statement -> expression
                Expression.identifier("a"),
                // Loop expression -> block -> expression statement -> expression
                Expression.identifier("b"),
            ]
        )
    }

    func testCompound() async {
        assertStatement(
            .compound([
                .expression(.identifier("a")),
                .expression(.identifier("b")),
            ]),
            iteratesAs: [
                Statement.compound([
                    Statement.expression(.identifier("a")),
                    Statement.expression(.identifier("b")),
                ]),
                Statement.expression(.identifier("a")),
                Statement.expression(.identifier("b")),
                Expression.identifier("a"),
                Expression.identifier("b"),
            ]
        )
    }

    func testSwitchNotInspectingBlocks() async throws {
        let switchExp = makeBlock("a")
        let stmt = Expression.switch(
            switchExp,
            cases: [
                .init(
                    patterns: [.expression(makeBlock("b"))],
                    statements: [.expression(.identifier("c"))]
                )
            ],
            defaultStatements: [
                .expression(.identifier("d"))
            ]
        )

        try assertNode(
            stmt,
            inspectingBlocks: false,
            iteratesAs: [
                // -- depth 0
                // switch
                el(stmt),

                // -- depth 1
                // switch -> exp
                el(switchExp),
                // switch -> case 0
                el(stmt.cases[0]),
                // switch -> default
                el(stmt.defaultCase),

                // -- depth 2
                // switch -> case 0 (patterns) 0 -> sub expression
                el(stmt.cases[0].casePatterns[0].subExpressions[0]),
                // switch -> case 0 -> body
                el(stmt.cases[0].body),
                // switch -> default -> body
                el(stmt.defaultCase?.body),

                // -- depth 3
                // switch -> case 0 -> body -> statement 0
                el(stmt.cases[0].body.statements[0]),
                // switch -> default -> body -> statement 0
                el(stmt.defaultCase?.body.statements[0]),

                // -- depth 4
                // switch -> case 0 -> body -> statement 0 -> expression 0
                el(stmt.cases[0].body.statements[0].asExpressions?.expressions[0]),
                // switch -> default -> body -> statement 0 -> expression 0
                el(stmt.defaultCase?.body.statements[0].asExpressions?.expressions[0]),
            ]
        )
    }

    func testSwitchInspectingBlocks() async throws {
        let switchExp = makeBlock("a")
        let stmt = Expression.switch(
            switchExp,
            cases: [
                .init(
                    patterns: [.expression(makeBlock("b"))],
                    statements: [.expression(.identifier("c"))]
                )
            ],
            defaultStatements: [
                .expression(.identifier("d"))
            ]
        )

        try assertNode(
            stmt,
            inspectingBlocks: true,
            iteratesAs: [
                // -- depth 0
                // switch
                el(stmt),

                // -- depth 1
                // switch -> exp
                el(switchExp),
                // switch -> case 0
                el(stmt.cases[0]),
                // switch -> default
                el(stmt.defaultCase),

                // -- depth 2
                // switch -> exp -> body
                el(switchExp.body),
                // switch -> case 0 (patterns) -> sub expression 0
                el(stmt.cases[0].casePatterns[0].subExpressions[0]),
                // switch -> case 0 -> body
                el(stmt.cases[0].body),
                // switch -> default -> body
                el(stmt.defaultCase?.body),

                // -- depth 3
                // switch -> exp -> body -> statements
                el(switchExp.body.statements[0]),
                // switch -> case 0 (patterns) 0 -> sub expression 0 -> body
                el(stmt.cases[0].casePatterns[0].subExpressions[0].asBlock?.body),
                // switch -> case 0 -> body -> statement 0
                el(stmt.cases[0].body.statements[0]),
                // switch -> default -> body -> statement 0
                el(stmt.defaultCase?.body.statements[0]),

                // -- depth 4
                // switch -> exp -> body -> statements -> expression
                el(switchExp.body.statements[0].asExpressions?.expressions[0]),
                // switch -> case 0 (patterns) 0 -> sub expression 0 -> body -> statement 0
                el(stmt.cases[0].casePatterns[0].subExpressions[0].asBlock?.body.statements[0]),
                // switch -> case 0 -> body -> statement 0 -> expression 0
                el(stmt.cases[0].body.statements[0].asExpressions?.expressions[0]),
                // switch -> default -> body -> statement 0 -> expression 0
                el(stmt.defaultCase?.body.statements[0].asExpressions?.expressions[0]),

                // -- depth 5
                // switch -> case 0 (patterns) 0 -> sub expression 0 -> body -> statement 0 -> expression 0
                el(stmt.cases[0].casePatterns[0].subExpressions[0].asBlock?.body.statements[0].asExpressions?.expressions[0]),
            ]
        )
    }

    func testDefer() async {
        assertStatement(
            .defer([
                .expression(.identifier("a")),
                .expression(.identifier("b")),
            ]),
            iteratesAs: [
                Statement.defer([
                    .expression(.identifier("a")),
                    .expression(.identifier("b")),
                ]),
                Statement.compound([
                    .expression(.identifier("a")),
                    .expression(.identifier("b")),
                ]),
                Statement.expression(.identifier("a")),
                Statement.expression(.identifier("b")),
                Expression.identifier("a"),
                Expression.identifier("b"),
            ]
        )
    }

    func testReturn() async {
        assertStatement(.return(nil), iteratesAs: [Statement.return(nil)])
    }

    func testReturnInspectingBlocks() async {
        assertStatement(
            .return(makeBlock("a")),
            inspectingBlocks: true,
            iteratesAs: [
                Statement.return(makeBlock("a")),
                makeBlock(),
                Statement.compound([Statement.expression(.identifier("a"))]),
                Statement.expression(.identifier("a")),
                Expression.identifier("a"),
            ]
        )
    }

    func testBreak() async {
        assertStatement(.break(), iteratesAs: [Statement.break()])
    }

    func testContinue() async {
        assertStatement(.continue(), iteratesAs: [Statement.continue()])
    }

    func testFallthourh() async {
        assertStatement(.fallthrough, iteratesAs: [Statement.fallthrough])
    }

    func testVariableDeclarationsNotInspectingBlocks() async {
        assertStatement(
            Statement.variableDeclarations([
                StatementVariableDeclaration(
                    identifier: "a",
                    type: .void,
                    ownership: .strong,
                    isConstant: false,
                    initialization: makeBlock("a")
                )
            ]),
            iteratesAs: [
                Statement.variableDeclarations([
                    StatementVariableDeclaration(
                        identifier: "a",
                        type: .void,
                        ownership: .strong,
                        isConstant: false,
                        initialization: makeBlock("a")
                    )
                ]),
                StatementVariableDeclaration(
                    identifier: "a",
                    type: .void,
                    ownership: .strong,
                    isConstant: false,
                    initialization: makeBlock("a")
                ),
                makeBlock("a"),
            ]
        )
    }

    func testVariableDeclarationsInspectingBlocks() async {
        assertStatement(
            Statement.variableDeclarations([
                StatementVariableDeclaration(
                    identifier: "a",
                    type: .void,
                    ownership: .strong,
                    isConstant: false,
                    initialization: makeBlock("a")
                )
            ]),
            inspectingBlocks: true,
            iteratesAs: [
                Statement.variableDeclarations([
                    StatementVariableDeclaration(
                        identifier: "a",
                        type: .void,
                        ownership: .strong,
                        isConstant: false,
                        initialization: makeBlock("a")
                    )
                ]),
                StatementVariableDeclaration(
                    identifier: "a",
                    type: .void,
                    ownership: .strong,
                    isConstant: false,
                    initialization: makeBlock("a")
                ),
                makeBlock("a"),
                Statement.compound([.expression(.identifier("a"))]),
                Statement.expression(.identifier("a")),
                Expression.identifier("a"),
            ]
        )
    }

    func testCastExpression() async {
        assertExpression(
            .cast(makeBlock(), type: .void),
            inspectingBlocks: true,
            iteratesAs: [
                Expression.cast(makeBlock(), type: .void),
                makeBlock(),
                Statement.compound([.expression(.identifier("a"))]),
                Statement.expression(.identifier("a")),
                Expression.identifier("a"),
            ]
        )
    }

    func testUnaryExpression() async {
        assertExpression(
            .unary(op: .negate, makeBlock("a")),
            inspectingBlocks: true,
            iteratesAs: [
                Expression.unary(op: .negate, makeBlock("a")),
                makeBlock(),
                Statement.compound([.expression(.identifier("a"))]),
                Statement.expression(.identifier("a")),
                Expression.identifier("a"),
            ]
        )
    }

    func testPrefixExpression() async {
        assertExpression(
            .prefix(op: .negate, makeBlock("a")),
            inspectingBlocks: true,
            iteratesAs: [
                Expression.prefix(op: .negate, makeBlock("a")),
                makeBlock(),
                Statement.compound([.expression(.identifier("a"))]),
                Statement.expression(.identifier("a")),
                Expression.identifier("a"),
            ]
        )
    }

    func testPostfixSubscriptExpression() async {
        assertExpression(
            makeBlock().sub(makeBlock("b")),
            inspectingBlocks: true,
            iteratesAs: [
                makeBlock().sub(makeBlock("b")),
                makeBlock(),
                makeBlock("b"),

                Statement.compound([.expression(.identifier("a"))]),
                Statement.compound([.expression(.identifier("b"))]),

                Statement.expression(.identifier("a")),
                Statement.expression(.identifier("b")),

                Expression.identifier("a"),
                Expression.identifier("b"),
            ]
        )
    }

    func testPostfixFunctionCallExpression() async {
        assertExpression(
            makeBlock("a").call([.unlabeled(makeBlock("b"))]),
            inspectingBlocks: true,
            iteratesAs: [
                makeBlock("a").call([.unlabeled(makeBlock("b"))]),
                makeBlock(),
                makeBlock("b"),

                Statement.compound([.expression(.identifier("a"))]),
                Statement.compound([.expression(.identifier("b"))]),

                Statement.expression(.identifier("a")),
                Statement.expression(.identifier("b")),

                Expression.identifier("a"),
                Expression.identifier("b"),
            ]
        )
    }

    func testParensExpression() async {
        assertExpression(
            .parens(makeBlock("a")),
            inspectingBlocks: true,
            iteratesAs: [
                Expression.parens(makeBlock("a")),
                makeBlock(),
                Statement.compound([.expression(.identifier("a"))]),
                Statement.expression(.identifier("a")),
                Expression.identifier("a"),
            ]
        )
    }

    func testArrayLiteralExpression() async {
        assertExpression(
            .arrayLiteral([makeBlock(), makeBlock("b")]),
            inspectingBlocks: true,
            iteratesAs: [
                Expression.arrayLiteral([makeBlock(), makeBlock("b")]),
                makeBlock(),
                makeBlock("b"),

                Statement.compound([.expression(.identifier("a"))]),
                Statement.compound([.expression(.identifier("b"))]),

                Statement.expression(.identifier("a")),
                Statement.expression(.identifier("b")),

                Expression.identifier("a"),
                Expression.identifier("b"),
            ]
        )
    }

    func testDictionaryLiteralExpression() async {
        assertExpression(
            .dictionaryLiteral([
                ExpressionDictionaryPair(key: makeBlock("a"), value: makeBlock("b"))
            ]),
            inspectingBlocks: false,
            iteratesAs: [
                Expression.dictionaryLiteral([
                    ExpressionDictionaryPair(key: makeBlock(), value: makeBlock("b"))
                ]),
                makeBlock(),
                makeBlock("b"),
            ]
        )

        assertExpression(
            .dictionaryLiteral([
                ExpressionDictionaryPair(key: makeBlock(), value: makeBlock("b"))
            ]),
            inspectingBlocks: true,
            iteratesAs: [
                Expression.dictionaryLiteral([
                    ExpressionDictionaryPair(key: makeBlock(), value: makeBlock("b"))
                ]),

                makeBlock(),
                makeBlock("b"),

                Statement.compound([.expression(.identifier("a"))]),
                Statement.compound([.expression(.identifier("b"))]),

                Statement.expression(.identifier("a")),
                Statement.expression(.identifier("b")),

                Expression.identifier("a"),
                Expression.identifier("b"),
            ]
        )
    }

    func testTernaryExpression() async {
        assertExpression(
            .ternary(
                makeBlock("a"),
                true: makeBlock("b"),
                false: makeBlock("c")
            ),
            inspectingBlocks: true,
            iteratesAs: [
                Expression.ternary(
                    makeBlock("a"),
                    true: makeBlock("b"),
                    false: makeBlock("c")
                ),

                makeBlock(),
                makeBlock("b"),
                makeBlock("c"),

                Statement.compound([.expression(.identifier("a"))]),
                Statement.compound([.expression(.identifier("b"))]),
                Statement.compound([.expression(.identifier("c"))]),

                Statement.expression(.identifier("a")),
                Statement.expression(.identifier("b")),
                Statement.expression(.identifier("c")),

                Expression.identifier("a"),
                Expression.identifier("b"),
                Expression.identifier("c"),
            ]
        )
    }

    func testPattern() async {
        let expr: IfExpression = .if(
            clauses: [
                .init(
                    pattern: .tuple([
                        .valueBindingPattern(constant: true, .identifier("a")),
                        .asType(
                            .tuple([
                                .valueBindingPattern(constant: false, .identifier("b")),
                                .expression(.constant(true)),
                            ]),
                            .int
                        ),
                    ]),
                    expression: .identifier("d")
                ),
            ],
            body: []
        )
        assertExpression(
            expr,
            iteratesAs: [
                expr,
                expr.conditionalClauses,
                Statement.compound([]),
                expr.conditionalClauses.clauses[0],
                Expression.constant(true),
                Expression.identifier("d"),
            ]
        )
    }

    /// When visiting expressions within blocks, enqueue them such that they happen
    /// only after expressions within the depth the block where visited.
    /// This allows the search to occur in a more controller breadth-first manner.
    func testStatementVisitOrder() async {
        assertStatement(
            .expressions([
                .identifier("a"),
                .block(parameters: [], return: .void, body: [.expression(.identifier("b"))]),
                .identifier("c"),
            ]),
            inspectingBlocks: true,
            iteratesAs: [
                Statement.expressions([
                    .identifier("a"),
                    .block(parameters: [], return: .void, body: [.expression(.identifier("b"))]),
                    .identifier("c"),
                ]),
                Expression.identifier("a"),
                Expression.block(
                    parameters: [],
                    return: .void,
                    body: [.expression(.identifier("b"))]
                ),
                Expression.identifier("c"),
                Statement.compound([.expression(.identifier("b"))]),
                Statement.expression(.identifier("b")),
                Expression.identifier("b"),
            ]
        )

        // Test with block inspection off, just in case.
        assertStatement(
            .expressions([
                .identifier("a"),
                .block(parameters: [], return: .void, body: [.expression(.identifier("b"))]),
                .identifier("c"),
            ]),
            inspectingBlocks: false,
            iteratesAs: [
                Statement.expressions([
                    .identifier("a"),
                    .block(parameters: [], return: .void, body: [.expression(.identifier("b"))]),
                    .identifier("c"),
                ]),
                Expression.identifier("a"),
                Expression.block(
                    parameters: [],
                    return: .void,
                    body: [.expression(.identifier("b"))]
                ),
                Expression.identifier("c"),
            ]
        )
    }

    func testLocalFunctionStatement_inspectBlocksFalse() async {
        assertStatement(
            .localFunction(
                signature: FunctionSignature(name: "f"),
                body: [
                    .expression(.identifier("a")),
                    .expression(.identifier("b")),
                ]
            ),
            inspectingBlocks: false,
            iteratesAs: [
                Statement.localFunction(
                    signature: FunctionSignature(name: "f"),
                    body: [
                        .expression(.identifier("a")),
                        .expression(.identifier("b")),
                    ]
                )
            ]
        )
    }

    func testLocalFunctionStatement_inspectBlocksTrue() async {
        assertStatement(
            .localFunction(
                signature: FunctionSignature(name: "f"),
                body: [
                    .expression(.identifier("a")),
                    .expression(.identifier("b")),
                ]
            ),
            inspectingBlocks: true,
            iteratesAs: [
                Statement.localFunction(
                    signature: FunctionSignature(name: "f"),
                    body: [
                        .expression(.identifier("a")),
                        .expression(.identifier("b")),
                    ]
                ),
                Statement.compound([
                    .expression(.identifier("a")),
                    .expression(.identifier("b")),
                ]),
                Statement.expression(.identifier("a")),
                Statement.expression(.identifier("b")),
                Expression.identifier("a"),
                Expression.identifier("b"),
            ]
        )
    }

    func testThrowStatement() async {
        assertStatement(
            .throw(.identifier("a")),
            iteratesAs: [
                Statement.throw(.identifier("a")),
                Expression.identifier("a"),
            ]
        )
    }

    func testIf() async {
        assertStatement(
            .if(.constant(true), body: [.do([.break()])], else: [.do([.continue()])]),
            iteratesAs: [
                Statement.if(.constant(true), body: [.do([.break()])], else: [.do([.continue()])]),
                Expression.if(.constant(true), body: [.do([.break()])], else: [.do([.continue()])]),
                [
                    .init(expression: .constant(true))
                ] as ConditionalClauses,
                Statement.compound([.do([.break()])]),
                Statement.compound([.do([.continue()])]),
                ConditionalClauseElement.init(expression: .constant(true)),
                Statement.do([.break()]),
                Statement.do([.continue()]),
                Expression.constant(true),
                Statement.compound([.break()]),
                Statement.compound([.continue()]),
                Statement.break(),
                Statement.continue(),
            ]
        )
    }

    func testIfLet() async {
        let stmt: Statement =
            .ifLet(
                .expression(.identifier("a")), .constant(true),
                body: [.do([.break()])],
                else: [.do([.continue()])]
            )
        assertStatement(
            stmt,
            iteratesAs: [
                stmt,
                Expression.ifLet(
                    .expression(.identifier("a")), .constant(true),
                    body: [.do([.break()])],
                    else: [.do([.continue()])]
                ),
                [
                    .init(pattern: .valueBindingPattern(constant: true, .expression(.identifier("a"))), expression: .constant(true)),
                ] as ConditionalClauses,
                Statement.compound([.do([.break()])]),
                Statement.compound([.do([.continue()])]),
                ConditionalClauseElement(pattern: .valueBindingPattern(constant: true, .expression(.identifier("a"))), expression: .constant(true)),
                Statement.do([.break()]),
                Statement.do([.continue()]),
                Expression.identifier("a"),
                Expression.constant(true),
                Statement.compound([.break()]),
                Statement.compound([.continue()]),
                Statement.break(),
                Statement.continue(),
            ]
        )
    }

    func testIf_multipleClauses() async {
        let stmt: Statement =
            .if(clauses: [
                .init(pattern: .expression(.identifier("a")), expression: .constant(true)),
                .init(pattern: .expression(.identifier("b")), expression: .constant(false)),
            ], body: [.do([.break()])], else: [.do([.continue()])])
        assertStatement(
            stmt,
            iteratesAs: [
                stmt,
                Expression.if(clauses: [
                    .init(pattern: .expression(.identifier("a")), expression: .constant(true)),
                    .init(pattern: .expression(.identifier("b")), expression: .constant(false)),
                ], body: [.do([.break()])], else: [.do([.continue()])]),
                [
                    .init(pattern: .expression(.identifier("a")), expression: .constant(true)),
                    .init(pattern: .expression(.identifier("b")), expression: .constant(false)),
                ] as ConditionalClauses,
                Statement.compound([.do([.break()])]),
                Statement.compound([.do([.continue()])]),
                ConditionalClauseElement(pattern: .expression(.identifier("a")), expression: .constant(true)),
                ConditionalClauseElement(pattern: .expression(.identifier("b")), expression: .constant(false)),
                Statement.do([.break()]),
                Statement.do([.continue()]),
                Expression.identifier("a"),
                Expression.constant(true),
                Expression.identifier("b"),
                Expression.constant(false),
                Statement.compound([.break()]),
                Statement.compound([.continue()]),
                Statement.break(),
                Statement.continue(),
            ]
        )
    }

    func testKeyPath() async {
        let exp: KeyPathExpression = .keyPath(.base(.identifier("String")))
        assertExpression(
            exp,
            iteratesAs: [exp]
        )
    }

    func testKeyPath_subscriptComponents() async {
        let exp: KeyPathExpression = .keyPath(.base(.postfixes(.base(.subscript([.unlabeled(.constant(0))])))))
        assertExpression(
            exp,
            iteratesAs: [
                exp,
                Expression.constant(0),
            ]
        )
    }
}

extension SyntaxNodeIteratorTests {
    typealias LazyIteratorElement<T: SyntaxNode> = ((T) -> SyntaxNode?, file: StaticString, line: UInt)
    typealias IteratorElement = (node: SyntaxNode, file: StaticString, line: UInt)

    /// Creates a test block which contains only a single statement containing an
    /// `Expression.identifier()` case with a given input value as the identifier.
    ///
    /// Used in tests to generate an expression that contains statements, to test
    /// iterating statements through expressions.
    private func makeBlock(_ identifier: String = "a") -> BlockLiteralExpression {
        return .block(
            parameters: [],
            return: .void,
            body: [.expression(.identifier(identifier))]
        )
    }

    private func assertExpression(
        _ source: SwiftAST.Expression,
        inspectingBlocks: Bool = false,
        iteratesAs expected: [SyntaxNode],
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let iterator =
            SyntaxNodeIterator(
                expression: source,
                inspectBlocks: inspectingBlocks
            )

        assertIterator(iterator: iterator, iteratesAs: expected, file: file, line: line)
    }

    private func assertStatement(
        _ source: Statement,
        inspectingBlocks: Bool = false,
        iteratesAs expected: [SyntaxNode],
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let iterator =
            SyntaxNodeIterator(
                statement: source,
                inspectBlocks: inspectingBlocks
            )

        assertIterator(iterator: iterator, iteratesAs: expected, file: file, line: line)
    }

    private func assertNodeLazily<T: SyntaxNode>(
        _ source: T,
        inspectingBlocks: Bool = false,
        iteratesAsKeyPaths expected: [LazyIteratorElement<T>],
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let iterator =
            SyntaxNodeIterator(
                node: source,
                inspectBlocks: inspectingBlocks
            )

        assertIterator(
            iterator: iterator,
            object: source,
            iteratesLazilyAs: expected,
            file: file,
            line: line
        )
    }

    private func assertNode(
        _ source: SyntaxNode,
        inspectingBlocks: Bool = false,
        iteratesAs expected: [IteratorElement],
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let iterator =
            SyntaxNodeIterator(
                node: source,
                inspectBlocks: inspectingBlocks
            )

        assertIterator(
            iterator: iterator,
            iteratesAs: expected,
            file: file,
            line: line
        )
    }

    private func assertIterator(
        iterator: SyntaxNodeIterator,
        iteratesAs expected: [SyntaxNode],
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        var list: [IteratorElement] = []

        for node in expected {
            list.append((
                node: node,
                file: file,
                line: line
            ))
        }

        assertIterator(
            iterator: iterator,
            iteratesAs: list,
            file: file,
            line: line
        )
    }

    private func assertIterator<T: SyntaxNode>(
        iterator: SyntaxNodeIterator,
        object: T,
        iteratesLazilyAs expectedLazy: [LazyIteratorElement<T>],
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        var expectedList: [IteratorElement] = []

        for (i, expLazy) in expectedLazy.enumerated() {
            guard let element = expLazy.0(object) else {
                XCTFail(
                    "Unexpected nil element iterator at index #\(i)",
                    file: expLazy.file,
                    line: expLazy.line
                )
                return
            }

            expectedList.append((element, expLazy.file, expLazy.line))
        }

        assertIterator(
            iterator: iterator,
            iteratesAs: expectedList,
            file: file,
            line: line
        )
    }

    private func assertIterator(
        iterator: SyntaxNodeIterator,
        iteratesAs expectedList: [IteratorElement],
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let resultList = Array(AnyIterator(iterator))

        for (i, (expected, actual)) in zip(expectedList, resultList).enumerated() {
            switch (expected.node, actual) {
            case (let exp as Statement, let act as Statement):
                if exp == act { continue }

                assertStatementsEqual(
                    actual: act,
                    expected: exp,
                    messageHeader: "Expected index \(i) of iterator to be:",
                    printTypes: true,
                    file: expected.file,
                    line: expected.line
                )

            case (let exp as SwiftAST.Expression, let act as SwiftAST.Expression):
                if exp == act { continue }

                assertExpressionsEqual(
                    actual: act,
                    expected: exp,
                    messageHeader: "Expected index \(i) of iterator to be:",
                    printTypes: true,
                    file: expected.file,
                    line: expected.line
                )

            case (let exp as CatchBlock, let act as CatchBlock):
                if exp == act { continue }

                if exp.pattern != act.pattern {
                    XCTFail(
                        """
                        Expected index \(i) of iterator are catch blocks with different patterns:

                        expected: \(exp.pattern?.description ?? "<nil>")
                        found: \(act.pattern?.description ?? "<nil>")
                        """,
                        file: expected.file,
                        line: expected.line
                    )
                } else if exp.body != act.body {
                    assertStatementsEqual(
                        actual: act.body,
                        expected: exp.body,
                        messageHeader: "Expected body of catch block at index \(i) of iterator to be:",
                        printTypes: true,
                        file: expected.file,
                        line: expected.line
                    )
                }

            case (let exp as StatementVariableDeclaration, let act as StatementVariableDeclaration):
                if exp == act { continue }

                XCTFail(
                    """
                    Expected index \(i) of iterator are unequal variable declarations:

                    expected: \(dumpNode(exp))
                    found: \(dumpNode(act))
                    """,
                    file: expected.file,
                    line: expected.line
                )

            case (let exp as SwitchCase, let act as SwitchCase):
                if exp == act { continue }

                XCTFail(
                    """
                    Expected index \(i) of iterator are unequal switch cases:

                    Expected:

                    \(dumpNode(exp))

                    Found:

                    \(dumpNode(act))
                    """,
                    file: expected.file,
                    line: expected.line
                )

            case (let exp as SwitchDefaultCase, let act as SwitchDefaultCase):
                if exp == act { continue }

                XCTFail(
                    """
                    Expected index \(i) of iterator are unequal switch default cases:

                    Expected:

                    \(dumpNode(exp))

                    Found:

                    \(dumpNode(act))
                    """,
                    file: expected.file,
                    line: expected.line
                )

            case (let exp as ConditionalClauses, let act as ConditionalClauses):
                if exp.isEqual(to: act) { continue }

                XCTFail(
                    """
                    Expected index \(i) of iterator are unequal conditional clauses:

                    Expected:

                    \(dumpNode(exp))

                    Found:

                    \(dumpNode(act))
                    """,
                    file: expected.file,
                    line: expected.line
                )

            case (let exp as ConditionalClauseElement, let act as ConditionalClauseElement):
                if exp.isEqual(to: act) { continue }

                XCTFail(
                    """
                    Expected index \(i) of iterator are unequal conditional clause elements:

                    Expected:

                    \(dumpNode(exp))

                    Found:

                    \(dumpNode(act))
                    """,
                    file: expected.file,
                    line: expected.line
                )

            default:
                XCTFail(
                    """
                    Items at index \(i) of type \(type(of: expected.node)) and \(type(of: actual)) \
                    cannot be compared.
                    """,
                    file: expected.file,
                    line: expected.line
                )
            }

            dumpFullIterators(expectedList, resultList, differenceIndex: i)

            return
        }

        if expectedList.count != resultList.count {
            XCTFail(
                """
                Mismatched result count: Expected \(expectedList.count) item(s) but \
                received \(resultList.count)
                """,
                file: file,
                line: expectedList.last?.line ?? line
            )
        }
    }

    func kp<T, S: SyntaxNode>(
        _ value: KeyPath<T, S>,
        file: StaticString = #filePath,
        line: UInt = #line
    ) -> LazyIteratorElement<T> {

        return ({ $0[keyPath: value] }, file, line)
    }

    func kp<T, S: SyntaxNode>(
        _ value: KeyPath<T, S?>,
        file: StaticString = #filePath,
        line: UInt = #line
    ) -> LazyIteratorElement<T> {

        return ({ $0[keyPath: value] }, file, line)
    }

    func el(
        _ value: SyntaxNode?,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws -> IteratorElement {

        guard let value = value else {
            throw Error.unexpectedNil
        }

        return (value, file, line)
    }

    func dumpFullIterators(
        _ expected: [IteratorElement],
        _ result: [SyntaxNode],
        differenceIndex: Int? = nil
    ) {

        print("Full iterators:")

        print("\nExpected:")
        dumpIterator(expected, differenceIndex: differenceIndex)

        print("\nActual:")
        dumpIterator(result, differenceIndex: differenceIndex)
    }

    func dumpIterator(_ sequence: [SyntaxNode], differenceIndex: Int? = nil) {
        for (i, node) in sequence.enumerated() {
            if i == differenceIndex {
                print("difference starts here => ", terminator: "")
            }
            print("#\(i) (<\(type(of: node))>): \(dumpNode(node))")
        }
    }

    func dumpIterator(_ sequence: [IteratorElement], differenceIndex: Int? = nil) {
        for (i, element) in sequence.enumerated() {
            if i == differenceIndex {
                print("difference starts here => ", terminator: "")
            }
            let node = element.0

            print("#\(i) (<\(type(of: node))>): \(dumpNode(node))")
        }
    }

    func dumpNode(_ node: SyntaxNode) -> String {
        switch node {
        case let node as SwiftAST.Expression:
            return node.description

        case let stmt as Statement:
            return "\(stmt)"

        case let clauses as ConditionalClauses:
            return "\(clauses)"

        case let clause as ConditionalClauseElement:
            return clause.description

        case let catchBlock as CatchBlock:
            let body = dumpNode(catchBlock.body)

            if let pattern = catchBlock.pattern {
                return "catch let \(pattern.description) \(body)"
            }

            return "catch \(body)"

        case let block as SwitchCase:
            let syntax = dumpNode(block.body)

            return syntax

        case let block as SwitchDefaultCase:
            let syntax = dumpNode(block.body)

            return syntax.description

        case let decl as StatementVariableDeclaration:
            var result = "\(decl.identifier): \(decl.type)"
            if let exp = decl.initialization {
                result += " = \(exp)"
            }

            return result

        default:
            return "<unknown SyntaxNode type \(type(of: node))>"
        }

        /* TODO: Re-implement pretty-printing of AST for tests
        switch node {
        case let node as Expression:
            return SwiftProducer.generateExpression(node)

        case let stmt as Statement:
            return SwiftProducer.generateStatement(stmt)

        case let catchBlock as CatchBlock:
            let body = SwiftProducer.generateStatement(catchBlock.body)

            if let pattern = catchBlock.pattern {
                return "catch let \(pattern.description) \(body)"
            }

            return "catch \(body)"

        case let block as SwitchCase:
            let syntax = SwiftProducer.generateStatement(.compound(block.statements))

            return syntax

        case let block as SwitchDefaultCase:
            let syntax = SwiftProducer.generateStatement(.compound(block.statements))

            return syntax.description

        case let decl as StatementVariableDeclaration:
            var result = "\(decl.identifier): \(decl.type)"
            if let exp = decl.initialization {
                result += " = \(exp)"
            }

            return result

        default:
            return "<unknown SyntaxNode type \(type(of: node))>"
        }
        */
    }

    private enum Error: Swift.Error {
        case unexpectedNil
    }
}
