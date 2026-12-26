// TODO: Make nested visits call `<node>.accept(self)` instead of `visit<Node>(<node>)`.
// TODO: This change right now as is affects ASTCorrectorExpressionPass and other
// TODO: constructs that rely on `visitExpression`/`visitStatement` to be the entry
// TODO: point for nested nodes.

/// Base class for `SyntaxNode` rewriters
open class AsyncSyntaxNodeRewriter: AsyncExpressionVisitor, AsyncStatementVisitor {
    public init() {

    }

    /// Visits an expression node
    ///
    /// - Parameter exp: An `Expression` to visit
    /// - Returns: Result of visiting the expression node
    open func visitExpression(_ exp: Expression) async -> Expression {
        await exp.accept(self)
    }

    /// Visits an assignment operation node
    ///
    /// - Parameter exp: An `AssignmentExpression` to visit
    /// - Returns: Result of visiting the assignment operation node
    open func visitAssignment(_ exp: AssignmentExpression) async -> Expression {
        exp.lhs = await visitExpression(exp.lhs)
        exp.rhs = await visitExpression(exp.rhs)

        return exp
    }

    /// Visits a binary operation node
    ///
    /// - Parameter exp: A `BinaryExpression` to visit
    /// - Returns: Result of visiting the binary operation node
    open func visitBinary(_ exp: BinaryExpression) async -> Expression {
        exp.lhs = await visitExpression(exp.lhs)
        exp.rhs = await visitExpression(exp.rhs)

        return exp
    }

    /// Visits a unary operation node
    ///
    /// - Parameter exp: A `UnaryExpression` to visit
    /// - Returns: Result of visiting the unary operation node
    open func visitUnary(_ exp: UnaryExpression) async -> Expression {
        exp.exp = await visitExpression(exp.exp)

        return exp
    }

    /// Visits a sizeof expression
    ///
    /// - Parameter exp: A `SizeOfExpression` to visit
    /// - Returns: Result of visiting the sizeof expression node
    open func visitSizeOf(_ exp: SizeOfExpression) async -> Expression {
        switch exp.value {
        case .expression(let innerExp):
            exp.value = .expression(await visitExpression(innerExp))

        case .type: break
        }

        return exp
    }

    /// Visits a prefix operation node
    ///
    /// - Parameter exp: A `PrefixExpression` to visit
    /// - Returns: Result of visiting the prefix operation node
    open func visitPrefix(_ exp: PrefixExpression) async -> Expression {
        exp.exp = await visitExpression(exp.exp)

        return exp
    }

    /// Visits a postfix operation node
    ///
    /// - Parameter exp: A `PostfixExpression` to visit
    /// - Returns: Result of visiting the postfix operation node
    open func visitPostfix(_ exp: PostfixExpression) async -> Expression {
        exp.exp = await visitExpression(exp.exp)

        switch exp.op {
        case let fc as FunctionCallPostfix:
            exp.op = await fc.replacingArguments(fc.arguments.asyncMap { await visitExpression($0.expression) })

        case let sub as SubscriptPostfix:
            exp.op = await sub.replacingArguments(sub.arguments.asyncMap { await visitExpression($0.expression) })

        default:
            break
        }

        return exp
    }

    /// Visits a constant node
    ///
    /// - Parameter exp: A `ConstantExpression` to visit
    /// - Returns: Result of visiting the constant node
    open func visitConstant(_ exp: ConstantExpression) async -> Expression {
        exp
    }

    /// Visits a parenthesized expression node
    ///
    /// - Parameter exp: A `ParensExpression` to visit
    /// - Returns: Result of visiting the parenthesis node
    open func visitParens(_ exp: ParensExpression) async -> Expression {
        exp.exp = await visitExpression(exp.exp)

        return exp
    }

    /// Visits an identifier node
    ///
    /// - Parameter exp: An `IdentifierExpression` to visit
    /// - Returns: Result of visiting the identifier node
    open func visitIdentifier(_ exp: IdentifierExpression) async -> Expression {
        exp
    }

    /// Visits an implicit member node
    ///
    /// - Parameter exp: An `ImplicitMemberExpression` to visit
    /// - Returns: Result of visiting the implicit member node
    open func visitImplicitMember(_ exp: ImplicitMemberExpression) async -> Expression {
        exp
    }

    /// Visits a type-casting expression node
    ///
    /// - Parameter exp: A `CastExpression` to visit
    /// - Returns: Result of visiting the cast node
    open func visitCast(_ exp: CastExpression) async -> Expression {
        exp.exp = await visitExpression(exp.exp)

        return exp
    }

    /// Visits a type-check expression node
    ///
    /// - Parameter exp: A `TypeCheckExpression` to visit
    /// - Returns: Result of visiting the type check node
    open func visitTypeCheck(_ exp: TypeCheckExpression) async -> Expression {
        exp.exp = await visitExpression(exp.exp)

        return exp
    }

    /// Visits an array literal node
    ///
    /// - Parameter exp: An `ArrayLiteralExpression` to visit
    /// - Returns: Result of visiting the array literal node
    open func visitArray(_ exp: ArrayLiteralExpression) async -> Expression {
        exp.items = await exp.items.asyncMap(visitExpression)

        return exp
    }

    /// Visits a dictionary literal node
    ///
    /// - Parameter exp: A `DictionaryLiteralExpression` to visit
    /// - Returns: Result of visiting the dictionary literal node
    open func visitDictionary(_ exp: DictionaryLiteralExpression) async -> Expression {
        exp.pairs = await exp.pairs.asyncMap { @SyntaxNodeActor pair in
            ExpressionDictionaryPair(
                key: await visitExpression(pair.key),
                value: await visitExpression(pair.value)
            )
        }

        return exp
    }

    /// Visits a block expression
    ///
    /// - Parameter exp: A `BlockLiteralExpression` to visit
    /// - Returns: Result of visiting the block expression node
    open func visitBlock(_ exp: BlockLiteralExpression) async -> Expression {
        exp.body = await _visitCompound(exp.body)

        return exp
    }

    /// Visits a ternary operation node
    ///
    /// - Parameter exp: A `TernaryExpression` to visit
    /// - Returns: Result of visiting the ternary expression node
    open func visitTernary(_ exp: TernaryExpression) async -> Expression {
        exp.exp = await visitExpression(exp.exp)
        exp.ifTrue = await visitExpression(exp.ifTrue)
        exp.ifFalse = await visitExpression(exp.ifFalse)

        return exp
    }

    /// Visits a tuple node
    ///
    /// - Parameter exp: A `TupleExpression` to visit
    /// - Returns: Result of visiting the tuple node
    open func visitTuple(_ exp: TupleExpression) async -> Expression {
        exp.elements = await exp.elements.asyncMap({ await .init(label: $0.label, exp: visitExpression($0.exp)) })

        return exp
    }

    /// Visits a selector reference node
    ///
    /// - Parameter exp: A `SelectorExpression` to visit
    /// - Returns: Result of visiting the selector node
    open func visitSelector(_ exp: SelectorExpression) async -> Expression {
        return exp
    }

    /// Visits a try expression node
    ///
    /// - Parameter exp: A try expression to visit
    /// - Returns: Result of visiting the try expression
    open func visitTry(_ exp: TryExpression) async -> Expression {
        exp.exp = await visitExpression(exp.exp)

        return exp
    }

    /// Visits an await expression node
    ///
    /// - Parameter exp: An await expression to visit
    /// - Returns: Result of visiting the await expression
    open func visitAwait(_ exp: AwaitExpression) async -> Expression {
        exp.exp = await visitExpression(exp.exp)

        return exp
    }

    /// Visits a repeat expression node
    ///
    /// - Parameter exp: A repeat expression to visit
    /// - Returns: Result of visiting the repeat expression
    open func visitRepeat(_ exp: RepeatExpression) async -> Expression {
        exp.exp = await visitExpression(exp.exp)

        return exp
    }

    /// Visits an each expression node
    ///
    /// - Parameter exp: An each expression to visit
    /// - Returns: Result of visiting the each expression
    open func visitEach(_ exp: EachExpression) async -> Expression {
        exp.exp = await visitExpression(exp.exp)

        return exp
    }

    /// Visits a key path expression node
    ///
    /// - Parameter exp: A key path expression to visit
    /// - Returns: Result of visiting the key path expression
    open func visitKeyPath(_ exp: KeyPathExpression) async -> Expression {
        exp.keyPathComponents = await exp.keyPathComponents.accept(self)

        return exp
    }

    /// Visits an unknown expression node
    ///
    /// - Parameter exp: An `UnknownExpression` to visit
    /// - Returns: Result of visiting the unknown expression node
    open func visitUnknown(_ exp: UnknownExpression) async -> Expression {
        exp
    }

    /// Visits a pattern from an expression
    ///
    /// - Parameter ptn: A `Pattern` to visit
    /// - Returns: Result of visiting the pattern node
    open func visitPattern(_ ptn: Pattern) async -> Pattern {
        switch ptn {
        case .expression(let exp):
            return await .expression(visitExpression(exp))

        case .tuple(let patterns, let type):
            return await .tuple(patterns.asyncMap(visitPattern), type)

        case .asType(let pattern, let type):
            return await .asType(visitPattern(pattern), type)

        case .valueBindingPattern(let constant, let pattern):
            return await .valueBindingPattern(constant: constant, visitPattern(pattern))

        case .optional(let pattern):
            return await .optional(visitPattern(pattern))

        case .identifier, .wildcard:
            return ptn
        }
    }

    /// Visits a statement node
    ///
    /// - Parameter stmt: A Statement to visit
    /// - Returns: Result of visiting the statement node
    open func visitStatement(_ stmt: Statement) async -> Statement {
        await stmt.accept(self)
    }

    /// Visits a compound statement with this visitor
    ///
    /// - Parameter stmt: A `CompoundStatement` to visit
    /// - Returns: Result of visiting the compound statement
    open func visitCompound(_ stmt: CompoundStatement) async -> Statement {
        for i in 0..<stmt.statements.count {
            stmt.statements[i] = await visitStatement(stmt.statements[i])
        }

        return stmt
    }

    /// Visits a conditional clause list of a conditional statement with this
    /// visitor
    ///
    /// - Parameter clauses: A ConditionalClauses to visit
    open func visitConditionalClauses(_ clauses: ConditionalClauses) async -> ConditionalClauses {
        clauses.clauses = await clauses.clauses.asyncMap(visitConditionalClauseElement(_:))

        return clauses
    }

    /// Visits a conditional clause element of a conditional clause list with this
    /// visitor
    ///
    /// - Parameter clauses: A ConditionalClauseElement to visit
    open func visitConditionalClauseElement(_ clause: ConditionalClauseElement) async -> ConditionalClauseElement {
        if let pattern = clause.pattern {
            clause.pattern = await visitPattern(pattern)
        }
        clause.expression = await visitExpression(clause.expression)

        return clause
    }

    /// Visits a `guard` statement with this visitor
    ///
    /// - Parameter stmt: A GuardStatement to visit
    /// - Returns: Result of visiting the `guard` statement node
    open func visitGuard(_ stmt: GuardStatement) async -> Statement {
        stmt.conditionalClauses = await visitConditionalClauses(stmt.conditionalClauses)
        stmt.elseBody = await _visitCompound(stmt.elseBody)

        return stmt
    }

    /// Visits an `if` expression with this visitor
    ///
    /// - Parameter stmt: An `IfExpression` to visit
    /// - Returns: Result of visiting the `if` expression node
    open func visitIf(_ stmt: IfExpression) async -> Expression {
        stmt.conditionalClauses = await visitConditionalClauses(stmt.conditionalClauses)
        stmt.body = await _visitCompound(stmt.body)
        if let elseBody = stmt.elseBody {
            stmt.elseBody = await visitElseBody(elseBody)
        }

        return stmt
    }

    /// Visits an `if` statement's else block with this visitor
    ///
    /// - Parameter stmt: An `if` statement's else block to visit
    open func visitElseBody(_ stmt: IfExpression.ElseBody) async -> IfExpression.ElseBody {
        switch stmt {
        case .else(let stmt):
            return await .else(_visitCompound(stmt))

        case .elseIf(let elseIf):
            let result = await visitIf(elseIf)
            if let elseIf = result as? IfExpression {
                return .elseIf(elseIf)
            }

            return .else([.expression(result)])
        }
    }

    /// Visits a `while` statement with this visitor
    ///
    /// - Parameter stmt: A `WhileStatement` to visit
    /// - Returns: Result of visiting the `while` statement node
    open func visitWhile(_ stmt: WhileStatement) async -> Statement {
        stmt.conditionalClauses = await visitConditionalClauses(stmt.conditionalClauses)
        stmt.body = await _visitCompound(stmt.body)

        return stmt
    }

    /// Visits a `switch` statement with this visitor
    ///
    /// - Parameter stmt: A `SwitchExpression` to visit
    /// - Returns: Result of visiting the `switch` statement node
    open func visitSwitch(_ stmt: SwitchExpression) async -> Expression {
        stmt.exp = await visitExpression(stmt.exp)

        stmt.cases = await stmt.cases.asyncMap(visitSwitchCase)

        if let defaultCase = stmt.defaultCase {
            stmt.defaultCase = await visitSwitchDefaultCase(defaultCase)
        }

        return stmt
    }

    /// Visits a `case` block from a `SwitchExpression`.
    ///
    /// - Parameter switchCase: A switch case block to visit
    open func visitSwitchCase(_ switchCase: SwitchCase) async -> SwitchCase {
        switchCase.casePatterns = await switchCase.casePatterns.asyncMap(visitSwitchCasePattern)
        switchCase.body = await _visitCompound(switchCase.body)

        return switchCase
    }

    /// Visits the pattern for a `case` block from a `SwitchExpression`.
    ///
    /// - Parameter casePattern: A switch case pattern to visit
    open func visitSwitchCasePattern(_ casePattern: SwitchCase.CasePattern) async -> SwitchCase.CasePattern {
        let whereClause: Expression?
        if let clause = casePattern.whereClause {
            whereClause = await visitExpression(clause)
        } else {
            whereClause = nil
        }

        return await .init(
            pattern: visitPattern(casePattern.pattern),
            whereClause: whereClause
        )
    }

    /// Visits a `default` block from a `SwitchExpression`.
    ///
    /// - Parameter defaultCase: A switch default case block to visit
    /// - Returns: Result of visiting the switch default case block
    open func visitSwitchDefaultCase(_ defaultCase: SwitchDefaultCase) async -> SwitchDefaultCase {
        defaultCase.body = await _visitCompound(defaultCase.body)

        return defaultCase
    }

    /// Visits a `do/while` statement with this visitor
    ///
    /// - Parameter stmt: A `RepeatWhileStatement` to visit
    /// - Returns: Result of visiting the `do/while` statement node
    open func visitRepeatWhile(_ stmt: RepeatWhileStatement) async -> Statement {
        stmt.exp = await visitExpression(stmt.exp)
        stmt.body = await _visitCompound(stmt.body)

        return stmt
    }

    /// Visits a `for` loop statement with this visitor
    ///
    /// - Parameter stmt: A `ForStatement` to visit
    /// - Returns: Result of visiting the `for` node
    open func visitFor(_ stmt: ForStatement) async -> Statement {
        stmt.pattern = await visitPattern(stmt.pattern)
        stmt.exp = await visitExpression(stmt.exp)
        stmt.body = await _visitCompound(stmt.body)

        return stmt
    }

    /// Visits a `do` statement node
    ///
    /// - Parameter stmt: A `DoStatement` to visit
    /// - Returns: Result of visiting the `do` statement
    open func visitDo(_ stmt: DoStatement) async -> Statement {
        stmt.body = await _visitCompound(stmt.body)
        stmt.catchBlocks = await stmt.catchBlocks.asyncMap(visitCatchBlock)

        return stmt
    }

    /// Visits a catch block from a `do` statement.
    ///
    /// - Parameter catchBlock: A `CatchBlock` to visit.
    /// - Returns: Result of visiting the catch block
    open func visitCatchBlock(_ catchBlock: CatchBlock) async -> CatchBlock {
        if let pattern = catchBlock.pattern {
            catchBlock.pattern = await visitPattern(pattern)
        }
        catchBlock.body = await _visitCompound(catchBlock.body)

        return catchBlock
    }

    /// Visits a `defer` statement node
    ///
    /// - Parameter stmt: A `DeferStatement` to visit
    /// - Returns: Result of visiting the `defer` statement
    open func visitDefer(_ stmt: DeferStatement) async -> Statement {
        stmt.body = await _visitCompound(stmt.body)

        return stmt
    }

    /// Visits a return statement
    ///
    /// - Parameter stmt: A `ReturnStatement` to visit
    /// - Returns: Result of visiting the `return` statement
    open func visitReturn(_ stmt: ReturnStatement) async -> Statement {
        if let exp = stmt.exp {
            stmt.exp = await visitExpression(exp)
        }

        return stmt
    }

    /// Visits a break statement
    ///
    /// - Parameter stmt: A `BreakStatement` to visit
    /// - Returns: Result of visiting the break statement
    open func visitBreak(_ stmt: BreakStatement) async -> Statement {
        stmt
    }

    /// Visits a fallthrough statement
    ///
    /// - Parameter stmt: A `FallthroughStatement` to visit
    /// - Returns: Result of visiting the fallthrough statement
    open func visitFallthrough(_ stmt: FallthroughStatement) async -> Statement {
        stmt
    }

    /// Visits a continue statement
    ///
    /// - Parameter stmt: A `ContinueStatement` to visit
    /// - Returns: Result of visiting the continue statement
    open func visitContinue(_ stmt: ContinueStatement) async -> Statement {
        stmt
    }

    /// Visits an expression sequence statement
    ///
    /// - Parameter stmt: An `ExpressionsStatement` to visit
    /// - Returns: Result of visiting the expressions statement
    open func visitExpressions(_ stmt: ExpressionsStatement) async -> Statement {
        for i in 0..<stmt.expressions.count {
            stmt.expressions[i] = await visitExpression(stmt.expressions[i])
        }

        return stmt
    }

    /// Visits a variable declaration statement
    ///
    /// - Parameter stmt: A `VariableDeclarationsStatement` to visit
    /// - Returns: Result of visiting the variables statement
    open func visitVariableDeclarations(_ stmt: VariableDeclarationsStatement) async -> Statement {
        for (i, decl) in stmt.decl.enumerated() {
            stmt.decl[i] = await visitStatementVariableDeclaration(decl)
        }

        return stmt
    }

    /// Visits a statement variable declaration from a `var` statement
    ///
    /// - Parameter decl: A `StatementVariableDeclaration` to visit
    /// - Returns: Result of visiting the variable declaration element
    open func visitStatementVariableDeclaration(_ decl: StatementVariableDeclaration) async -> StatementVariableDeclaration {
        if let initialization = decl.initialization {
            decl.initialization = await visitExpression(initialization)
        }

        return decl
    }

    /// Visits a local function statement
    ///
    /// - Parameter stmt: A `LocalFunctionStatement` to visit
    /// - Returns: Result of visiting the local function statement node
    open func visitLocalFunction(_ stmt: LocalFunctionStatement) async -> Statement {
        for (i, parameter) in stmt.function.parameters.enumerated() {
            if let defaultValue = parameter.defaultValue {
                stmt.function.parameters[i].defaultValue = await visitExpression(defaultValue)
            }
        }

        stmt.function.body = await _visitCompound(stmt.function.body)

        return stmt
    }

    /// Visits a throw statement
    ///
    /// - Parameter stmt: A `ThrowStatement` to visit
    /// - Returns: Result of visiting the throw node
    open func visitThrow(_ stmt: ThrowStatement) async -> Statement {
        stmt.exp = await visitExpression(stmt.exp)

        return stmt
    }

    private func _visitCompound(_ stmt: CompoundStatement) async -> CompoundStatement {
        let result = await visitStatement(stmt)

        if let result = result as? CompoundStatement {
            return result
        }

        return CompoundStatement(statements: [result])
    }

    /// Visits an unknown statement node
    ///
    /// - Parameter stmt: An UnknownStatement to visit
    /// - Returns: Result of visiting the unknown statement context
    open func visitUnknown(_ stmt: UnknownStatement) async -> Statement {
        stmt
    }
}
