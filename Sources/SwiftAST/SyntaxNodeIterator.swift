/// A class for iterating over Statement and Expression trees in first-in-first-out
/// order (i.e. depth-first).
@SyntaxNodeActor
public final class SyntaxNodeIterator: @SyntaxNodeActor IteratorProtocol {
    private var queue: [SyntaxNode] = []

    /// If `true`, iteration inspects statements within block expressions
    var inspectBlocks: Bool

    public init(expression: Expression, inspectBlocks: Bool) {
        self.inspectBlocks = inspectBlocks
        self.queue = [expression]
    }

    public init(statement: Statement, inspectBlocks: Bool) {
        self.inspectBlocks = inspectBlocks
        self.queue = [statement]
    }

    public init(node: SyntaxNode, inspectBlocks: Bool) {
        self.inspectBlocks = inspectBlocks
        self.queue = [node]
    }

    public func next() -> SyntaxNode? {
        if queue.isEmpty {
            return nil
        }

        let next = queue.removeFirst()

        switch next {
        case
            is LocalFunctionStatement where !inspectBlocks,
            is BlockLiteralExpression where !inspectBlocks:

            break

        default:
            enqueue(contentsOf: next.children)
        }

        return next
    }

    private func enqueue(pattern: Pattern) {
        enqueue(contentsOf: pattern.subExpressions)
    }

    private func enqueue(_ syntaxNode: SyntaxNode) {
        queue.append(syntaxNode)
    }

    private func enqueue<S: Sequence>(contentsOf seq: S) where S.Element: SyntaxNode {
        queue.append(contentsOf: seq.map { $0 })
    }
}

@SyntaxNodeActor
public final class SyntaxNodeSequence: @SyntaxNodeActor Sequence {
    private var node: SyntaxNode
    private var inspectBlocks: Bool

    public init(node: SyntaxNode, inspectBlocks: Bool) {
        self.node = node
        self.inspectBlocks = inspectBlocks
    }

    public func makeIterator() -> SyntaxNodeIterator {
        SyntaxNodeIterator(node: node, inspectBlocks: inspectBlocks)
    }
}
