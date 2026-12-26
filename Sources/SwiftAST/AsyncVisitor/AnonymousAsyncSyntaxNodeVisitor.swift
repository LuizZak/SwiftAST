/// An anonymous asynchronous syntax visitor that reports visits to `SyntaxNode`
/// objects to an external listener closure.
public final class AnonymousAsyncSyntaxNodeVisitor: AsyncExpressionVisitor, AsyncStatementVisitor, Sendable {
    public typealias ExprResult = Void
    public typealias StmtResult = Void

    public let listener: (SyntaxNode) async -> Void

    public init(listener: @escaping (SyntaxNode) async -> Void) {
        self.listener = listener
    }

    /// Visits an expression node
    ///
    /// - Parameter exp: An Expression to visit
    public func visitExpression(_ exp: Expression) async {
        await exp.accept(self)
    }

    /// Visits an assignment operation node
    ///
    /// - Parameter exp: An AssignmentExpression to visit
    public func visitAssignment(_ exp: AssignmentExpression) async {
        await listener(exp)

        await visitExpression(exp.lhs)
        await visitExpression(exp.rhs)
    }

    /// Visits a binary operation node
    ///
    /// - Parameter exp: A BinaryExpression to visit
    public func visitBinary(_ exp: BinaryExpression) async {
        await listener(exp)

        await visitExpression(exp.lhs)
        await visitExpression(exp.rhs)
    }

    /// Visits a unary operation node
    ///
    /// - Parameter exp: A UnaryExpression to visit
    public func visitUnary(_ exp: UnaryExpression) async {
        await listener(exp)

        await visitExpression(exp.exp)
    }

    /// Visits a sizeof expression
    ///
    /// - Parameter exp: A SizeOfExpression to visit
    public func visitSizeOf(_ exp: SizeOfExpression) async {
        await listener(exp)

        switch exp.value {
        case .expression(let innerExp):
            await visitExpression(innerExp)

        case .type:
            break
        }
    }

    /// Visits a prefix operation node
    ///
    /// - Parameter exp: A PrefixExpression to visit
    public func visitPrefix(_ exp: PrefixExpression) async {
        await listener(exp)

        await visitExpression(exp.exp)
    }

    /// Visits a postfix operation node
    ///
    /// - Parameter exp: A PostfixExpression to visit
    public func visitPostfix(_ exp: PostfixExpression) async {
        await listener(exp)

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
    public func visitConstant(_ exp: ConstantExpression) async {
        await listener(exp)
    }

    /// Visits a parenthesized expression node
    ///
    /// - Parameter exp: A ParensExpression to visit
    public func visitParens(_ exp: ParensExpression) async {
        await listener(exp)

        await visitExpression(exp.exp)
    }

    /// Visits an identifier node
    ///
    /// - Parameter exp: An IdentifierExpression to visit
    public func visitIdentifier(_ exp: IdentifierExpression) async {
        await listener(exp)
    }

    /// Visits an implicit member node
    ///
    /// - Parameter exp: An ImplicitMemberExpression to visit
    public func visitImplicitMember(_ exp: ImplicitMemberExpression) async {
        await listener(exp)
    }

    /// Visits a type-casting expression node
    ///
    /// - Parameter exp: A CastExpression to visit
    public func visitCast(_ exp: CastExpression) async {
        await listener(exp)

        await visitExpression(exp.exp)
    }

    /// Visits a type-check expression node
    ///
    /// - Parameter exp: A type check expression to visit
    public func visitTypeCheck(_ exp: TypeCheckExpression) async {
        await listener(exp)

        await visitExpression(exp.exp)
    }

    /// Visits an array literal node
    ///
    /// - Parameter exp: An ArrayLiteralExpression to visit
    public func visitArray(_ exp: ArrayLiteralExpression) async {
        await listener(exp)

        await exp.items.asyncForEach(visitExpression)
    }

    /// Visits a dictionary literal node
    ///
    /// - Parameter exp: A DictionaryLiteralExpression to visit
    public func visitDictionary(_ exp: DictionaryLiteralExpression) async {
        await listener(exp)

        await exp.pairs.asyncForEach { pair in
            await visitExpression(pair.key)
            await visitExpression(pair.value)
        }
    }

    /// Visits a block expression
    ///
    /// - Parameter exp: A BlockLiteralExpression to visit
    public func visitBlock(_ exp: BlockLiteralExpression) async {
        await listener(exp)

        await visitStatement(exp.body)
    }

    /// Visits a ternary operation node
    ///
    /// - Parameter exp: A TernaryExpression to visit
    public func visitTernary(_ exp: TernaryExpression) async {
        await listener(exp)

        await visitExpression(exp.exp)
        await visitExpression(exp.ifTrue)
        await visitExpression(exp.ifFalse)
    }

    /// Visits a tuple node
    ///
    /// - Parameter exp: A tuple expression to visit
    public func visitTuple(_ exp: TupleExpression) async {
        await listener(exp)

        await exp.subExpressions.asyncForEach(visitExpression)
    }

    /// Visits a selector reference node
    ///
    /// - Parameter exp: A selector reference expression to visit
    public func visitSelector(_ exp: SelectorExpression) async {
        await listener(exp)
    }

    /// Visits a try expression node
    ///
    /// - Parameter exp: A try expression to visit
    public func visitTry(_ exp: TryExpression) async {
        await listener(exp)
    }

    /// Visits an await expression node
    ///
    /// - Parameter exp: An await expression to visit
    public func visitAwait(_ exp: AwaitExpression) async {
        await listener(exp)
    }

    /// Visits a repeat expression node
    ///
    /// - Parameter exp: A repeat expression to visit
    public func visitRepeat(_ exp: RepeatExpression) async {
        await listener(exp)
    }

    /// Visits an each expression node
    ///
    /// - Parameter exp: An each expression to visit
    public func visitEach(_ exp: EachExpression) async {
        await listener(exp)
    }

    /// Visits a key path expression node
    ///
    /// - Parameter exp: A key path expression to visit
    public func visitKeyPath(_ exp: KeyPathExpression) async {
        await listener(exp)

        await exp.subExpressions.asyncForEach(visitExpression)
    }

    /// Visits an unknown expression node
    ///
    /// - Parameter exp: An UnknownExpression to visit
    public func visitUnknown(_ exp: UnknownExpression) async {
        await listener(exp)
    }

    /// Visits a pattern from an expression
    ///
    /// - Parameter ptn: A Pattern to visit
    public func visitPattern(_ ptn: Pattern) async {
        await ptn.subExpressions.asyncForEach(visitExpression)
    }

    /// Visits a statement node
    ///
    /// - Parameter stmt: A Statement to visit
    public func visitStatement(_ stmt: Statement) async {
        await stmt.accept(self)
    }

    /// Visits a compound statement with this visitor
    ///
    /// - Parameter stmt: A CompoundStatement to visit
    public func visitCompound(_ stmt: CompoundStatement) async {
        await listener(stmt)

        await stmt.statements.asyncForEach(visitStatement)
    }

    /// Visits a conditional clause list of a conditional statement with this
    /// visitor
    ///
    /// - Parameter clauses: A ConditionalClauses to visit
    public func visitConditionalClauses(_ clauses: ConditionalClauses) async {
        await listener(clauses)

        await clauses.clauses.asyncForEach(visitConditionalClauseElement)
    }

    /// Visits a conditional clause element of a conditional clause list with this
    /// visitor
    ///
    /// - Parameter clauses: A ConditionalClauseElement to visit
    public func visitConditionalClauseElement(_ clause: ConditionalClauseElement) async {
        await listener(clause)

        if let pattern = clause.pattern {
            await visitPattern(pattern)
        }

        await visitExpression(clause.expression)
    }

    /// Visits a `guard` statement with this visitor
    ///
    /// - Parameter stmt: A `guard` statement to visit
    /// - Returns: Result of visiting the `guard` statement node
    public func visitGuard(_ stmt: GuardStatement) async {
        await listener(stmt)

        await visitStatement(stmt.elseBody)
    }

    /// Visits an `if` statement with this visitor
    ///
    /// - Parameter stmt: An IfExpression to visit
    public func visitIf(_ stmt: IfExpression) async {
        await listener(stmt)

        await visitConditionalClauses(stmt.conditionalClauses)
        await visitStatement(stmt.body)

        if let elseBody = stmt.elseBody {
            await visitElseBody(elseBody)
        }
    }

    /// Visits an `if` statement's else block with this visitor
    ///
    /// - Parameter stmt: An `if` statement's else block to visit
    public func visitElseBody(_ stmt: IfExpression.ElseBody) async {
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
    public func visitSwitch(_ stmt: SwitchExpression) async {
        await listener(stmt)

        await visitExpression(stmt.exp)

        await stmt.cases.asyncForEach { await visitSwitchCase($0) }

        if let defaultCase = stmt.defaultCase {
            await visitSwitchDefaultCase(defaultCase)
        }
    }

    /// Visits a `case` block from a `SwitchExpression`.
    ///
    /// - Parameter switchCase: A switch case block to visit
    public func visitSwitchCase(_ switchCase: SwitchCase) async {
        await switchCase.casePatterns.asyncForEach(visitSwitchCasePattern)
        await switchCase.statements.asyncForEach(visitStatement)
    }

    /// Visits the pattern for a `case` block from a `SwitchExpression`.
    ///
    /// - Parameter casePattern: A switch case pattern to visit
    public func visitSwitchCasePattern(_ casePattern: SwitchCase.CasePattern) async {
        await visitPattern(casePattern.pattern)
        if let whereClause = casePattern.whereClause {
            await visitExpression(whereClause)
        }
    }

    /// Visits a `default` block from a `SwitchExpression`.
    ///
    /// - Parameter defaultCase: A switch default case block to visit
    public func visitSwitchDefaultCase(_ defaultCase: SwitchDefaultCase) async {
        await defaultCase.statements.asyncForEach(visitStatement)
    }

    /// Visits a `while` statement with this visitor
    ///
    /// - Parameter stmt: A WhileStatement to visit
    public func visitWhile(_ stmt: WhileStatement) async {
        await listener(stmt)

        await visitConditionalClauses(stmt.conditionalClauses)
        await visitStatement(stmt.body)
    }

    /// Visits a `do/while` statement with this visitor
    ///
    /// - Parameter stmt: A RepeatWhileStatement to visit
    public func visitRepeatWhile(_ stmt: RepeatWhileStatement) async {
        await listener(stmt)

        await visitExpression(stmt.exp)
        await visitStatement(stmt.body)
    }

    /// Visits a `for` loop statement with this visitor
    ///
    /// - Parameter stmt: A ForStatement to visit
    public func visitFor(_ stmt: ForStatement) async {
        await listener(stmt)

        await visitPattern(stmt.pattern)
        await visitExpression(stmt.exp)
        await visitStatement(stmt.body)
    }

    /// Visits a `do` statement node
    ///
    /// - Parameter stmt: A DoStatement to visit
    public func visitDo(_ stmt: DoStatement) async {
        await listener(stmt)

        await visitStatement(stmt.body)
    }

    /// Visits a `catch` block from a `DoStatement`.
    ///
    /// - Parameter stmt: A catch block to visit
    public func visitCatchBlock(_ block: CatchBlock) async {
        await listener(block)

        if let pattern = block.pattern {
            await visitPattern(pattern)
        }

        await visitCompound(block.body)
    }

    /// Visits a `defer` statement node
    ///
    /// - Parameter stmt: A DeferStatement to visit
    public func visitDefer(_ stmt: DeferStatement) async {
        await listener(stmt)

        await visitStatement(stmt.body)
    }

    /// Visits a return statement
    ///
    /// - Parameter stmt: A ReturnStatement to visit
    public func visitReturn(_ stmt: ReturnStatement) async {
        await listener(stmt)

        if let exp = stmt.exp {
            await visitExpression(exp)
        }
    }

    /// Visits a break statement
    ///
    /// - Parameter stmt: A BreakStatement to visit
    public func visitBreak(_ stmt: BreakStatement) async {
        await listener(stmt)
    }

    /// Visits a fallthrough statement
    ///
    /// - Parameter stmt: A FallthroughStatement to visit
    public func visitFallthrough(_ stmt: FallthroughStatement) async {
        await listener(stmt)
    }

    /// Visits a continue statement
    ///
    /// - Parameter stmt: A ContinueStatement to visit
    public func visitContinue(_ stmt: ContinueStatement) async {
        await listener(stmt)
    }

    /// Visits an expression sequence statement
    ///
    /// - Parameter stmt: An ExpressionsStatement to visit
    public func visitExpressions(_ stmt: ExpressionsStatement) async {
        await listener(stmt)

        await stmt.expressions.asyncForEach(visitExpression)
    }

    /// Visits a variable declaration statement
    ///
    /// - Parameter stmt: A VariableDeclarationsStatement to visit
    public func visitVariableDeclarations(_ stmt: VariableDeclarationsStatement) async {
        await listener(stmt)

        await stmt.decl.asyncForEach(visitStatementVariableDeclaration)
    }

    /// Visits a variable declaration statement's element
    ///
    /// - Parameter stmt: A variable declaration statement's element to visit
    public func visitStatementVariableDeclaration(_ decl: StatementVariableDeclaration) async {
        await listener(decl)

        if let initialization = decl.initialization {
            await visitExpression(initialization)
        }
    }

    /// Visits a local function statement
    ///
    /// - Parameter stmt: A LocalFunctionStatement to visit
    public func visitLocalFunction(_ stmt: LocalFunctionStatement) async {
        await listener(stmt)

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
    public func visitThrow(_ stmt: ThrowStatement) async {
        await listener(stmt)

        await visitExpression(stmt.exp)
    }

    /// Visits an unknown statement node
    ///
    /// - Parameter stmt: An UnknownStatement to visit
    public func visitUnknown(_ stmt: UnknownStatement) async {
        await listener(stmt)
    }
}
