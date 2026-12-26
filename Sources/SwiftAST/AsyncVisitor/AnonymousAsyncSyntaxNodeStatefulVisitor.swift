/// An anonymous asynchronous syntax visitor that reports visits to `SyntaxNode`
/// objects to an external listener closure, along with a state, returning a new
/// state that is passed to nested visits.
@SyntaxNodeActor
public final class AnonymousAsyncSyntaxNodeStatefulVisitor<State: Sendable>: AsyncStatementStatefulVisitor {
    public typealias StmtResult = Void

    public let listener: @Sendable (SyntaxNode, State) async -> State

    public init(listener: @Sendable @escaping (SyntaxNode, State) async -> State) {
        self.listener = listener
    }

    /// Visits a statement node
    ///
    /// - Parameter stmt: A Statement to visit
    public func visitStatement(_ stmt: Statement, state: State) async {
        await stmt.accept(self, state: state)
    }

    /// Visits a compound statement with this visitor
    ///
    /// - Parameter stmt: A CompoundStatement to visit
    public func visitCompound(_ stmt: CompoundStatement, state: State) async {
        let state = await listener(stmt, state)

        await stmt.statements.asyncForEach { await visitStatement($0, state: state) }
    }

    /// Visits a conditional clause list of a conditional statement with this
    /// visitor
    ///
    /// - Parameter clauses: A conditional clause list to visit
    public func visitConditionalClauses(_ clauses: ConditionalClauses, state: State) async {
        let state = await listener(clauses, state)

        await clauses.clauses.asyncForEach { await visitConditionalClauseElement($0, state: state) }
    }

    /// Visits a conditional clause element of a conditional clause list with this
    /// visitor
    ///
    /// - Parameter clauses: A conditional clause element to visit
    public func visitConditionalClauseElement(_ clause: ConditionalClauseElement, state: State) async {
        _ = await listener(clause, state)
    }

    /// Visits a `guard` statement with this visitor
    ///
    /// - Parameter stmt: A `guard` statement to visit
    public func visitGuard(_ stmt: GuardStatement, state: State) async {
        let state = await listener(stmt, state)

        await visitStatement(stmt.elseBody, state: state)
    }

    /// Visits an `if` statement with this visitor
    ///
    /// - Parameter stmt: An IfExpression to visit
    public func visitIf(_ stmt: IfExpression, state: State) async {
        let state = await listener(stmt, state)

        await visitStatement(stmt.body, state: state)
        if let elseBody = stmt.elseBody {
            await visitElseBody(elseBody, state: state)
        }
    }

    /// Visits an `if` statement's else block with this visitor
    ///
    /// - Parameter stmt: An `if` statement's else block to visit
    public func visitElseBody(_ stmt: IfExpression.ElseBody, state: State) async {
        switch stmt {
        case .else(let stmt):
            await visitCompound(stmt, state: state)
        case .elseIf(let elseIf):
            await visitIf(elseIf, state: state)
        }
    }

    /// Visits a `while` statement with this visitor
    ///
    /// - Parameter stmt: A WhileStatement to visit
    public func visitWhile(_ stmt: WhileStatement, state: State) async {
        let state = await listener(stmt, state)

        await visitStatement(stmt.body, state: state)
    }

    /// Visits a `switch` statement with this visitor
    ///
    /// - Parameter stmt: A SwitchExpression to visit
    public func visitSwitch(_ stmt: SwitchExpression, state: State) async {
        let state = await listener(stmt, state)

        await stmt.cases.asyncForEach { await visitSwitchCase($0, state: state) }

        if let defaultCase = stmt.defaultCase {
            await visitSwitchDefaultCase(defaultCase, state: state)
        }
    }

    /// Visits a `case` block from a `SwitchExpression`.
    ///
    /// - Parameter switchCase: A switch case block to visit
    public func visitSwitchCase(_ switchCase: SwitchCase, state: State) async {
        let state = await listener(switchCase, state)

        await visitStatement(switchCase.body, state: state)
    }

    /// Visits the pattern for a `case` block from a `SwitchExpression`.
    ///
    /// - Parameter casePattern: A switch case pattern to visit
    public func visitSwitchCasePattern(_ casePattern: SwitchCase.CasePattern, state: State) async {

    }

    /// Visits a `default` block from a `SwitchExpression`.
    ///
    /// - Parameter defaultCase: A switch default case block to visit
    /// - Returns: Result of visiting the switch default case block
    public func visitSwitchDefaultCase(_ defaultCase: SwitchDefaultCase, state: State) async {
        let state = await listener(defaultCase, state)

        await visitStatement(defaultCase.body, state: state)
    }

    /// Visits a `do/while` statement with this visitor
    ///
    /// - Parameter stmt: A RepeatWhileStatement to visit
    public func visitRepeatWhile(_ stmt: RepeatWhileStatement, state: State) async {
        let state = await listener(stmt, state)

        await visitStatement(stmt.body, state: state)
    }

    /// Visits a `for` loop statement with this visitor
    ///
    /// - Parameter stmt: A ForStatement to visit
    public func visitFor(_ stmt: ForStatement, state: State) async {
        let state = await listener(stmt, state)

        await visitStatement(stmt.body, state: state)
    }

    /// Visits a `do` statement node
    ///
    /// - Parameter stmt: A DoStatement to visit
    public func visitDo(_ stmt: DoStatement, state: State) async {
        let state = await listener(stmt, state)

        await visitStatement(stmt.body, state: state)
    }

    /// Visits a `catch` block from a `DoStatement`.
    ///
    /// - Parameter stmt: A catch block to visit
    /// - Returns: Result of visiting the catch block
    public func visitCatchBlock(_ block: CatchBlock, state: State) async {
        let state = await listener(block, state)

        await visitCompound(block.body, state: state)
    }

    /// Visits a `defer` statement node
    ///
    /// - Parameter stmt: A DeferStatement to visit
    public func visitDefer(_ stmt: DeferStatement, state: State) async {
        _ = await listener(stmt, state)

        await visitStatement(stmt.body, state: state)
    }

    /// Visits a return statement
    ///
    /// - Parameter stmt: A ReturnStatement to visit
    public func visitReturn(_ stmt: ReturnStatement, state: State) async {
        _ = await listener(stmt, state)
    }

    /// Visits a break statement
    ///
    /// - Parameter stmt: A BreakStatement to visit
    public func visitBreak(_ stmt: BreakStatement, state: State) async {
        _ = await listener(stmt, state)
    }

    /// Visits a fallthrough statement
    ///
    /// - Parameter stmt: A FallthroughStatement to visit
    public func visitFallthrough(_ stmt: FallthroughStatement, state: State) async {
        _ = await listener(stmt, state)
    }

    /// Visits a continue statement
    ///
    /// - Parameter stmt: A ContinueStatement to visit
    public func visitContinue(_ stmt: ContinueStatement, state: State) async {
        _ = await listener(stmt, state)
    }

    /// Visits an expression sequence statement
    ///
    /// - Parameter stmt: An ExpressionsStatement to visit
    public func visitExpressions(_ stmt: ExpressionsStatement, state: State) async {
        _ = await listener(stmt, state)
    }

    /// Visits a variable declaration statement
    ///
    /// - Parameter stmt: A VariableDeclarationsStatement to visit
    public func visitVariableDeclarations(_ stmt: VariableDeclarationsStatement, state: State) async {
        let state = await listener(stmt, state)

        for decl in stmt.decl {
            await visitStatementVariableDeclaration(decl, state: state)
        }
    }

    /// Visits a variable declaration statement's element
    ///
    /// - Parameter stmt: A variable declaration statement's element to visit
    public func visitStatementVariableDeclaration(_ decl: StatementVariableDeclaration, state: State) async {
        _ = await listener(decl, state)
    }

    /// Visits a local function statement
    ///
    /// - Parameter stmt: A LocalFunctionStatement to visit
    public func visitLocalFunction(_ stmt: LocalFunctionStatement, state: State) async {
        let state = await listener(stmt, state)

        await visitStatement(stmt.function.body, state: state)
    }

    /// Visits a throw statement
    ///
    /// - Parameter stmt: A ThrowStatement to visit
    public func visitThrow(_ stmt: ThrowStatement, state: State) async {
        _ = await listener(stmt, state)
    }

    /// Visits an unknown statement node
    ///
    /// - Parameter stmt: An UnknownStatement to visit
    public func visitUnknown(_ stmt: UnknownStatement, state: State) async {
        _ = await listener(stmt, state)
    }
}
