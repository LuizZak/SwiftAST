/// Represents the base protocol for asynchronous visitors of an expression tree.
///
/// Visitors visit nodes while performing operations on each node along the way,
/// returning the resulting value after done traversing.
@SyntaxNodeActor
public protocol AsyncExpressionVisitor: Sendable {
    associatedtype ExprResult
    associatedtype ElseBodyResult = ExprResult
    associatedtype SwitchCaseResult = ExprResult
    associatedtype SwitchCasePatternResult = ExprResult
    associatedtype SwitchDefaultCaseResult = ExprResult
    associatedtype PatternResult = ExprResult

    /// Visits an expression node
    ///
    /// - Parameter expression: Expression to visit
    /// - Returns: Result of visiting the expression node
    func visitExpression(_ expression: Expression) async -> ExprResult

    /// Visits an assignment operation node
    ///
    /// - Parameter exp: An assignment expression to visit
    /// - Returns: Result of visiting the assignment operation node
    func visitAssignment(_ exp: AssignmentExpression) async -> ExprResult

    /// Visits a binary operation node
    ///
    /// - Parameter exp: A binary expression to visit
    /// - Returns: Result of visiting the binary operation node
    func visitBinary(_ exp: BinaryExpression) async -> ExprResult

    /// Visits a unary operation node
    ///
    /// - Parameter exp: A unary expression to visit
    /// - Returns: Result of visiting the unary operation node
    func visitUnary(_ exp: UnaryExpression) async -> ExprResult

    /// Visits a sizeof expression
    ///
    /// - Parameter exp: A sizeof expression to visit
    /// - Returns: Result of visiting the size of expression
    func visitSizeOf(_ exp: SizeOfExpression) async -> ExprResult

    /// Visits a prefix operation node
    ///
    /// - Parameter exp: A prefix expression to visit
    /// - Returns: Result of visiting the prefix operation node
    func visitPrefix(_ exp: PrefixExpression) async -> ExprResult

    /// Visits a postfix operation node
    ///
    /// - Parameter exp: A postfix expression to visit
    /// - Returns: Result of visiting the postfix operation node
    func visitPostfix(_ exp: PostfixExpression) async -> ExprResult

    /// Visits a constant node
    ///
    /// - Parameter exp: A constant expression to visit
    /// - Returns: Result of visiting the constant node
    func visitConstant(_ exp: ConstantExpression) async -> ExprResult

    /// Visits a parenthesized expression node
    ///
    /// - Parameter exp: A parenthesized expression to visit
    /// - Returns: Result of visiting the parenthesis node
    func visitParens(_ exp: ParensExpression) async -> ExprResult

    /// Visits an identifier node
    ///
    /// - Parameter exp: An identifier expression to visit
    /// - Returns: Result of visiting the identifier node
    func visitIdentifier(_ exp: IdentifierExpression) async -> ExprResult

    /// Visits an implicit member node
    ///
    /// - Parameter exp: An implicit member expression to visit
    /// - Returns: Result of visiting the implicit member node
    func visitImplicitMember(_ exp: ImplicitMemberExpression) async -> ExprResult

    /// Visits a type-casting expression node
    ///
    /// - Parameter exp: A cast expression to visit
    /// - Returns: Result of visiting the cast node
    func visitCast(_ exp: CastExpression) async -> ExprResult

    /// Visits a type-check expression node
    ///
    /// - Parameter exp: A type check expression to visit
    /// - Returns: Result of visiting the type check node
    func visitTypeCheck(_ exp: TypeCheckExpression) async -> ExprResult

    /// Visits an array literal node
    ///
    /// - Parameter exp: An array literal expression to visit
    /// - Returns: Result of visiting the array literal node
    func visitArray(_ exp: ArrayLiteralExpression) async -> ExprResult

    /// Visits a dictionary literal node
    ///
    /// - Parameter exp: A dictionary literal expression to visit
    /// - Returns: Result of visiting the dictionary literal node
    func visitDictionary(_ exp: DictionaryLiteralExpression) async -> ExprResult

    /// Visits a block expression
    ///
    /// - Parameter exp: A block literal expression to visit
    /// - Returns: Result of visiting the block expression node
    func visitBlock(_ exp: BlockLiteralExpression) async -> ExprResult

    /// Visits a ternary operation node
    ///
    /// - Parameter exp: A ternary expression to visit
    /// - Returns: Result of visiting the ternary expression node
    func visitTernary(_ exp: TernaryExpression) async -> ExprResult

    /// Visits a tuple node
    ///
    /// - Parameter exp: A tuple expression to visit
    /// - Returns: Result of visiting the tuple node
    func visitTuple(_ exp: TupleExpression) async -> ExprResult

    /// Visits a selector reference node
    ///
    /// - Parameter exp: A selector reference expression to visit
    /// - Returns: Result of visiting the selector reference node
    func visitSelector(_ exp: SelectorExpression) async -> ExprResult

    /// Visits a try expression node
    ///
    /// - Parameter exp: A try expression to visit
    /// - Returns: Result of visiting the try expression
    func visitTry(_ exp: TryExpression) async -> ExprResult

    /// Visits an await expression node
    ///
    /// - Parameter exp: An await expression to visit
    /// - Returns: Result of visiting the await expression
    func visitAwait(_ exp: AwaitExpression) async -> ExprResult

    /// Visits a repeat expression node
    ///
    /// - Parameter exp: A repeat expression to visit
    /// - Returns: Result of visiting the repeat expression
    func visitRepeat(_ exp: RepeatExpression) async -> ExprResult

    /// Visits an each expression node
    ///
    /// - Parameter exp: An each expression to visit
    /// - Returns: Result of visiting the each expression
    func visitEach(_ exp: EachExpression) async -> ExprResult

    /// Visits an `if` expression with this visitor
    ///
    /// - Parameter stmt: An `if` expression to visit
    /// - Returns: Result of visiting the `if` expression node
    func visitIf(_ exp: IfExpression) async -> ExprResult

    /// Visits an `if` expression's else block with this visitor
    ///
    /// - Parameter stmt: An `if` expression's else block to visit
    /// - Returns: Result of visiting the `if` expression's else block node
    func visitElseBody(_ exp: IfExpression.ElseBody) async -> ElseBodyResult

    /// Visits a `switch` expression with this visitor
    ///
    /// - Parameter stmt: A switch expression to visit
    /// - Returns: Result of visiting the `switch` expression node
    func visitSwitch(_ exp: SwitchExpression) async -> ExprResult

    /// Visits a `case` block from a `SwitchExpression`.
    ///
    /// - Parameter switchCase: A switch case block to visit
    /// - Returns: Result of visiting the switch case block
    func visitSwitchCase(_ switchCase: SwitchCase) async -> SwitchCaseResult

    /// Visits the pattern for a `case` block from a `SwitchExpression`.
    ///
    /// - Parameter casePattern: A switch case pattern to visit
    /// - Returns: Result of visiting the switch case pattern
    func visitSwitchCasePattern(_ casePattern: SwitchCase.CasePattern) async -> SwitchCasePatternResult

    /// Visits a `default` block from a `SwitchExpression`.
    ///
    /// - Parameter defaultCase: A switch default case block to visit
    /// - Returns: Result of visiting the switch default case block
    func visitSwitchDefaultCase(_ defaultCase: SwitchDefaultCase) async -> SwitchDefaultCaseResult

    /// Visits a key path expression.
    ///
    /// - Parameter keyPath: A key path expression to visit
    /// - Returns: Result of visiting the key path expression
    func visitKeyPath(_ exp: KeyPathExpression) async -> ExprResult

    /// Visits an unknown expression node
    ///
    /// - Parameter exp: An unknown expression to visit
    /// - Returns: Result of visiting the unknown expression node
    func visitUnknown(_ exp: UnknownExpression) async -> ExprResult

    /// Visits a pattern
    ///
    /// - Parameter pattern: A pattern to visit
    /// - Returns: Result of visiting the pattern
    func visitPattern(_ pattern: Pattern) async -> PatternResult
}
