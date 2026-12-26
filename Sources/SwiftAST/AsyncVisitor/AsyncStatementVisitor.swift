/// Protocol for asynchronous visitors of `Statement` nodes.
///
/// Visitors visit nodes while performing operations on each node along the way,
/// returning the resulting value after done traversing.
@SyntaxNodeActor
public protocol AsyncStatementVisitor: Sendable {
    associatedtype StmtResult
    associatedtype ConditionalClausesResult = StmtResult
    associatedtype ConditionalClauseElementResult = StmtResult
    associatedtype CatchBlockResult = StmtResult
    associatedtype StatementVariableDeclarationResult = StmtResult

    /// Visits a statement node
    ///
    /// - Parameter statement: Statement to visit
    /// - Returns: Result of visiting the statement node
    func visitStatement(_ statement: Statement) async -> StmtResult

    /// Visits a compound statement with this visitor
    ///
    /// - Parameter stmt: A compound statement to visit
    /// - Returns: Result of visiting the compound statement
    func visitCompound(_ stmt: CompoundStatement) async -> StmtResult

    /// Visits a conditional clause list of a conditional statement with this
    /// visitor
    ///
    /// - Parameter clauses: A conditional clause list to visit
    /// - Returns: Result of visiting the conditional clause node
    func visitConditionalClauses(_ clauses: ConditionalClauses) async -> ConditionalClausesResult

    /// Visits a conditional clause element of a conditional clause list with this
    /// visitor
    ///
    /// - Parameter clauses: A conditional clause element to visit
    /// - Returns: Result of visiting the conditional clause element node
    func visitConditionalClauseElement(_ clause: ConditionalClauseElement) async -> ConditionalClauseElementResult

    /// Visits a `guard` statement with this visitor
    ///
    /// - Parameter stmt: A `guard` statement to visit
    /// - Returns: Result of visiting the `guard` statement node
    func visitGuard(_ stmt: GuardStatement) async -> StmtResult

    /// Visits a `while` statement with this visitor
    ///
    /// - Parameter stmt: A while statement to visit
    /// - Returns: Result of visiting the `while` statement node
    func visitWhile(_ stmt: WhileStatement) async -> StmtResult

    /// Visits a `do/while` statement with this visitor
    ///
    /// - Parameter stmt: A while statement to visit
    /// - Returns: Result of visiting the `do/while` statement node
    func visitRepeatWhile(_ stmt: RepeatWhileStatement) async -> StmtResult

    /// Visits a `for` loop statement with this visitor
    ///
    /// - Parameter stmt: A for statement to visit
    /// - Returns: Result of visiting the `for` node
    func visitFor(_ stmt: ForStatement) async -> StmtResult

    /// Visits a `do` statement node
    ///
    /// - Parameter stmt: A do statement to visit
    /// - Returns: Result of visiting the `do` statement
    func visitDo(_ stmt: DoStatement) async -> StmtResult

    /// Visits a `catch` block from a `DoStatement`.
    ///
    /// - Parameter block: A catch block to visit
    /// - Returns: Result of visiting the catch block
    func visitCatchBlock(_ block: CatchBlock) async -> CatchBlockResult

    /// Visits a `defer` statement node
    ///
    /// - Parameter stmt: A defer statement to visit
    /// - Returns: Result of visiting the `defer` statement
    func visitDefer(_ stmt: DeferStatement) async -> StmtResult

    /// Visits a return statement
    ///
    /// - Parameter stmt: A return statement to visit
    /// - Returns: Result of visiting the `return` statement
    func visitReturn(_ stmt: ReturnStatement) async -> StmtResult

    /// Visits a break statement
    ///
    /// - Parameter stmt: A break statement to visit
    /// - Returns: Result of visiting the break statement
    func visitBreak(_ stmt: BreakStatement) async -> StmtResult

    /// Visits a fallthrough statement
    ///
    /// - Parameter stmt: A fallthrough statement to visit
    /// - Returns: Result of visiting the fallthrough statement
    func visitFallthrough(_ stmt: FallthroughStatement) async -> StmtResult

    /// Visits a continue statement
    ///
    /// - Parameter stmt: A continue statement to visit
    /// - Returns: Result of visiting the continue statement
    func visitContinue(_ stmt: ContinueStatement) async -> StmtResult

    /// Visits an expression sequence statement
    ///
    /// - Parameter stmt: An expression sequence statement to visit
    /// - Returns: Result of visiting the expressions statement
    func visitExpressions(_ stmt: ExpressionsStatement) async -> StmtResult

    /// Visits a variable declaration statement
    ///
    /// - Parameter stmt: A variable declaration statement to visit
    /// - Returns: Result of visiting the variables statement
    func visitVariableDeclarations(_ stmt: VariableDeclarationsStatement) async -> StmtResult

    /// Visits a variable declaration statement's element
    ///
    /// - Parameter stmt: A variable declaration statement's element to visit
    /// - Returns: Result of visiting the variable declaration statement's element
    func visitStatementVariableDeclaration(_ decl: StatementVariableDeclaration) async -> StatementVariableDeclarationResult

    /// Visits a local function statement
    ///
    /// - Parameter stmt: A local function statement to visit
    /// - Returns: Result of visiting the local function statement node
    func visitLocalFunction(_ stmt: LocalFunctionStatement) async -> StmtResult

    /// Visits a throw statement
    ///
    /// - Parameter stmt: A throw statement to visit
    /// - Returns: Result of visiting the throw statement node
    func visitThrow(_ stmt: ThrowStatement) async -> StmtResult

    /// Visits an unknown statement node
    ///
    /// - Parameter stmt: An unknown statement to visit
    /// - Returns: Result of visiting the unknown statement context
    func visitUnknown(_ stmt: UnknownStatement) async -> StmtResult
}
