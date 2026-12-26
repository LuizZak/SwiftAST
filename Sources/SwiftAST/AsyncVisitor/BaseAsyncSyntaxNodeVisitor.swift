/// A base class for creating asynchronous syntax node visitors that contains
/// boilerplate visiting code.
///
/// Inheriting from this class and overriding each `visit<>` call intercepts the
/// traversal into the syntax nodes, and allows customization of said traversal.
/// Calling `node.accept(self)` resumes crawling into a syntax node.
open class BaseAsyncSyntaxNodeVisitor: AsyncExpressionVisitor, AsyncStatementVisitor, Sendable {
    public typealias ExprResult = Void
    public typealias StmtResult = Void

    public init() {

    }

    /// Visits an expression node
    ///
    /// - Parameter exp: An Expression to visit
    open func visitExpression(_ exp: Expression) async {
        await exp.accept(self)
    }

    /// Visits an assignment operation node
    ///
    /// - Parameter exp: An AssignmentExpression to visit
    open func visitAssignment(_ exp: AssignmentExpression) async {
        await visitExpression(exp.lhs)
        await visitExpression(exp.rhs)
    }

    /// Visits a binary operation node
    ///
    /// - Parameter exp: A BinaryExpression to visit
    open func visitBinary(_ exp: BinaryExpression) async {
        await visitExpression(exp.lhs)
        await visitExpression(exp.rhs)
    }

    /// Visits a unary operation node
    ///
    /// - Parameter exp: A UnaryExpression to visit
    open func visitUnary(_ exp: UnaryExpression) async {
        await visitExpression(exp.exp)
    }

    /// Visits a sizeof expression
    ///
    /// - Parameter exp: A SizeOfExpression to visit
    open func visitSizeOf(_ exp: SizeOfExpression) async {
        switch exp.value {
        case .expression(let innerExp):
            await visitExpression(innerExp)

        case .type: break
        }
    }

    /// Visits a prefix operation node
    ///
    /// - Parameter exp: A PrefixExpression to visit
    open func visitPrefix(_ exp: PrefixExpression) async {
        await visitExpression(exp.exp)
    }

    /// Visits a postfix operation node
    ///
    /// - Parameter exp: A PostfixExpression to visit
    open func visitPostfix(_ exp: PostfixExpression) async {
        await visitExpression(exp.exp)

        switch exp.op {
        case let fc as FunctionCallPostfix:
            await fc.arguments.asyncForEach { await visitExpression($0.expression) }

        case let sub as SubscriptPostfix:
            await sub.arguments.asyncForEach { await visitExpression($0.expression) }

        default:
            break
        }
    }

    /// Visits a constant node
    ///
    /// - Parameter exp: A ConstantExpression to visit
    open func visitConstant(_ exp: ConstantExpression) async {

    }

    /// Visits a parenthesized expression node
    ///
    /// - Parameter exp: A ParensExpression to visit
    open func visitParens(_ exp: ParensExpression) async {
        await visitExpression(exp.exp)
    }

    /// Visits an identifier node
    ///
    /// - Parameter exp: An IdentifierExpression to visit
    open func visitIdentifier(_ exp: IdentifierExpression) async {

    }

    /// Visits an implicit member node
    ///
    /// - Parameter exp: An ImplicitMemberExpression to visit
    public func visitImplicitMember(_ exp: ImplicitMemberExpression) async {

    }

    /// Visits a type-casting expression node
    ///
    /// - Parameter exp: A CastExpression to visit
    open func visitCast(_ exp: CastExpression) async {
        await visitExpression(exp.exp)
    }

    /// Visits a type-check expression node
    ///
    /// - Parameter exp: A type check expression to visit
    open func visitTypeCheck(_ exp: TypeCheckExpression) async {
        await visitExpression(exp.exp)
    }

    /// Visits an array literal node
    ///
    /// - Parameter exp: An ArrayLiteralExpression to visit
    open func visitArray(_ exp: ArrayLiteralExpression) async {
        await exp.items.asyncForEach(visitExpression)
    }

    /// Visits a dictionary literal node
    ///
    /// - Parameter exp: A DictionaryLiteralExpression to visit
    open func visitDictionary(_ exp: DictionaryLiteralExpression) async {
        await exp.pairs.asyncForEach { pair in
            await visitExpression(pair.key)
            await visitExpression(pair.value)
        }
    }

    /// Visits a block expression
    ///
    /// - Parameter exp: A BlockLiteralExpression to visit
    open func visitBlock(_ exp: BlockLiteralExpression) async {
        await visitStatement(exp.body)
    }

    /// Visits a ternary operation node
    ///
    /// - Parameter exp: A TernaryExpression to visit
    open func visitTernary(_ exp: TernaryExpression) async {
        await visitExpression(exp.exp)
        await visitExpression(exp.ifTrue)
        await visitExpression(exp.ifFalse)
    }

    /// Visits a tuple node
    ///
    /// - Parameter exp: A tuple expression to visit
    /// - Returns: Result of visiting this tuple node
    open func visitTuple(_ exp: TupleExpression) async {
        await exp.subExpressions.asyncForEach(visitExpression)
    }

    /// Visits a selector reference node
    ///
    /// - Parameter exp: A selector reference expression to visit
    /// - Returns: Result of visiting this tuple node
    open func visitSelector(_ exp: SelectorExpression) async {

    }

    /// Visits a try expression node
    ///
    /// - Parameter exp: A try expression to visit
    open func visitTry(_ exp: TryExpression) async {

    }

    /// Visits an await expression node
    ///
    /// - Parameter exp: An await expression to visit
    open func visitAwait(_ exp: AwaitExpression) async {

    }

    /// Visits a repeat expression node
    ///
    /// - Parameter exp: A repeat expression to visit
    open func visitRepeat(_ exp: RepeatExpression) async {

    }

    /// Visits an each expression node
    ///
    /// - Parameter exp: An each expression to visit
    open func visitEach(_ exp: EachExpression) async {

    }

    /// Visits a key path expression
    open func visitKeyPath(_ exp: KeyPathExpression) async {
        await exp.subExpressions.asyncForEach(visitExpression)
    }

    /// Visits an unknown expression node
    ///
    /// - Parameter exp: An UnknownExpression to visit
    open func visitUnknown(_ exp: UnknownExpression) async {

    }

    /// Visits a pattern from an expression
    ///
    /// - Parameter ptn: A Pattern to visit
    open func visitPattern(_ ptn: Pattern) async {
        await ptn.subExpressions.asyncForEach(visitExpression)
    }

    /// Visits a statement node
    ///
    /// - Parameter stmt: A Statement to visit
    open func visitStatement(_ stmt: Statement) async {
        await stmt.accept(self)
    }

    /// Visits a compound statement with this visitor
    ///
    /// - Parameter stmt: A CompoundStatement to visit
    open func visitCompound(_ stmt: CompoundStatement) async {
        await stmt.statements.asyncForEach(visitStatement)
    }

    /// Visits a conditional clause list of a conditional statement with this
    /// visitor
    ///
    /// - Parameter clauses: A ConditionalClauses to visit
    open func visitConditionalClauses(_ clauses: ConditionalClauses) async {
        await clauses.clauses.asyncForEach(visitConditionalClauseElement)
    }

    /// Visits a conditional clause element of a conditional clause list with this
    /// visitor
    ///
    /// - Parameter clauses: A ConditionalClauseElement to visit
    open func visitConditionalClauseElement(_ clause: ConditionalClauseElement) async {
        if let pattern = clause.pattern {
            await visitPattern(pattern)
        }
        await visitExpression(clause.expression)
    }

    /// Visits a `guard` statement with this visitor
    ///
    /// - Parameter stmt: A GuardStatement to visit
    open func visitGuard(_ stmt: GuardStatement) async {
        await visitConditionalClauses(stmt.conditionalClauses)
        await visitStatement(stmt.elseBody)
    }

    /// Visits an `if` statement with this visitor
    ///
    /// - Parameter stmt: An IfExpression to visit
    open func visitIf(_ stmt: IfExpression) async {
        await visitConditionalClauses(stmt.conditionalClauses)
        await visitStatement(stmt.body)

        if let elseBody = stmt.elseBody {
            await visitElseBody(elseBody)
        }
    }

    /// Visits an `if` statement's else block with this visitor
    ///
    /// - Parameter stmt: An `if` statement's else block to visit
    open func visitElseBody(_ stmt: IfExpression.ElseBody) async {
        switch stmt {
        case .else(let stmt):
            await visitCompound(stmt)
        case .elseIf(let elseIf):
            await visitIf(elseIf)
        }
    }

    /// Visits a `switch` statement with this visitor
    ///
    /// - Parameter stmt: A SwitchExpression to visit
    open func visitSwitch(_ stmt: SwitchExpression) async {
        await visitExpression(stmt.exp)

        await stmt.cases.asyncForEach { await visitSwitchCase($0) }

        if let defaultCase = stmt.defaultCase {
            await visitSwitchDefaultCase(defaultCase)
        }
    }

    /// Visits a `case` block from a `SwitchExpression`.
    ///
    /// - Parameter switchCase: A switch case block to visit
    open func visitSwitchCase(_ switchCase: SwitchCase) async {
        await switchCase.casePatterns.asyncForEach(visitSwitchCasePattern(_:))
        await switchCase.statements.asyncForEach(visitStatement)
    }

    /// Visits the pattern for a `case` block from a `SwitchExpression`.
    ///
    /// - Parameter casePattern: A switch case pattern to visit
    open func visitSwitchCasePattern(_ casePattern: SwitchCase.CasePattern) async {
        await visitPattern(casePattern.pattern)
        if let whereClause = casePattern.whereClause {
            await visitExpression(whereClause)
        }
    }

    /// Visits a `default` block from a `SwitchExpression`.
    ///
    /// - Parameter defaultCase: A switch default case block to visit
    open func visitSwitchDefaultCase(_ defaultCase: SwitchDefaultCase) async {
        await defaultCase.statements.asyncForEach(visitStatement)
    }

    /// Visits a `while` statement with this visitor
    ///
    /// - Parameter stmt: A WhileStatement to visit
    open func visitWhile(_ stmt: WhileStatement) async {
        await visitConditionalClauses(stmt.conditionalClauses)
        await visitStatement(stmt.body)
    }

    /// Visits a `do/while` statement with this visitor
    ///
    /// - Parameter stmt: A DoWhileStatement to visit
    open func visitRepeatWhile(_ stmt: RepeatWhileStatement) async {
        await visitExpression(stmt.exp)
        await visitStatement(stmt.body)
    }

    /// Visits a `for` loop statement with this visitor
    ///
    /// - Parameter stmt: A ForStatement to visit
    open func visitFor(_ stmt: ForStatement) async {
        await visitPattern(stmt.pattern)
        await visitExpression(stmt.exp)
        await visitStatement(stmt.body)
    }

    /// Visits a `do` statement node
    ///
    /// - Parameter stmt: A DoStatement to visit
    open func visitDo(_ stmt: DoStatement) async {
        await visitStatement(stmt.body)
        // NOTE: This should call visitCatchBlock for the catch blocks attached!
    }

    /// Visits a `catch` block from a `DoStatement`.
    ///
    /// - Parameter stmt: A catch block to visit
    open func visitCatchBlock(_ block: CatchBlock) async {
        if let pattern = block.pattern {
            await visitPattern(pattern)
        }

        await visitCompound(block.body)
    }

    /// Visits a `defer` statement node
    ///
    /// - Parameter stmt: A DeferStatement to visit
    open func visitDefer(_ stmt: DeferStatement) async {
        await visitStatement(stmt.body)
    }

    /// Visits a return statement
    ///
    /// - Parameter stmt: A ReturnStatement to visit
    open func visitReturn(_ stmt: ReturnStatement) async {
        if let exp = stmt.exp {
            await visitExpression(exp)
        }
    }

    /// Visits a break statement
    ///
    /// - Parameter stmt: A BreakStatement to visit
    open func visitBreak(_ stmt: BreakStatement) async {

    }

    /// Visits a fallthrough statement
    ///
    /// - Parameter stmt: A FallthroughStatement to visit
    open func visitFallthrough(_ stmt: FallthroughStatement) async {

    }

    /// Visits a continue statement
    ///
    /// - Parameter stmt: A ContinueStatement to visit
    open func visitContinue(_ stmt: ContinueStatement) async {

    }

    /// Visits an expression sequence statement
    ///
    /// - Parameter stmt: An ExpressionsStatement to visit
    open func visitExpressions(_ stmt: ExpressionsStatement) async {
        await stmt.expressions.asyncForEach(visitExpression)
    }

    /// Visits a variable declaration statement
    ///
    /// - Parameter stmt: A VariableDeclarationsStatement to visit
    open func visitVariableDeclarations(_ stmt: VariableDeclarationsStatement) async {
        for i in 0..<stmt.decl.count {
            await visitStatementVariableDeclaration(stmt.decl[i])
        }
    }

    /// Visits a variable declaration statement's element
    ///
    /// - Parameter stmt: A variable declaration statement's element to visit
    open func visitStatementVariableDeclaration(_ decl: StatementVariableDeclaration) async {
        if let initialization = decl.initialization {
            await visitExpression(initialization)
        }
    }

    /// Visits a local function statement
    ///
    /// - Parameter stmt: A LocalFunctionStatement to visit
    open func visitLocalFunction(_ stmt: LocalFunctionStatement) async {
        for parameter in stmt.function.parameters {
            if let defaultValue = parameter.defaultValue {
                await visitExpression(defaultValue)
            }
        }

        await visitStatement(stmt.function.body)
    }

    /// Visits a throw statement
    ///
    /// - Parameter stmt: A ThrowStatement to visit
    open func visitThrow(_ stmt: ThrowStatement) async {
        await visitExpression(stmt.exp)
    }

    /// Visits an unknown statement node
    ///
    /// - Parameter stmt: An UnknownStatement to visit
    open func visitUnknown(_ stmt: UnknownStatement) async {

    }
}
