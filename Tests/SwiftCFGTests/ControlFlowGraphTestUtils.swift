import Testing
import SwiftAST
import MiniGraphviz

@testable import SwiftCFG

internal func sanitize(
    _ graph: ControlFlowGraph,
    expectsUnreachable: Bool = false,
    expectsNonExitEndNodes: Bool = false,
    sourceLocation: SourceLocation = #_sourceLocation
) {

    if !graph.nodes.contains(where: { $0 === graph.entry }) {
        Issue.record(
            """
            Graph's entry node is not currently present in nodes array
            """,
            sourceLocation: sourceLocation
        )
    }
    if !graph.nodes.contains(where: { $0 === graph.exit }) {
        Issue.record(
            """
            Graph's exit node is not currently present in nodes array
            """,
            sourceLocation: sourceLocation
        )
    }

    if graph.entry.node !== graph.exit.node {
        Issue.record(
            """
            Graph's entry and exit nodes must point to the same AST node
            """,
            sourceLocation: sourceLocation
        )
    }

    for edge in graph.edges {
        if !graph.containsNode(edge.start) {
            Issue.record(
                """
                Edge contains reference for node that is not present in graph: \(edge.start.node)
                """,
            sourceLocation: sourceLocation
            )
        }
        if !graph.containsNode(edge.end) {
            Issue.record(
                """
                Edge contains reference for node that is not present in graph: \(edge.end.node)
                """,
            sourceLocation: sourceLocation
            )
        }
    }

    for node in graph.nodes {
        if node is ControlFlowSubgraphNode {
            Issue.record(
                """
                Found non-expanded subgraph node: \(node.node)
                """,
            sourceLocation: sourceLocation
            )
        }

        if graph.allEdges(for: node).isEmpty && node !== graph.entry && node !== graph.exit {
            Issue.record(
                """
                Found a free node with no edges or connections: \(node.node)
                """,
                sourceLocation: sourceLocation
            )

            continue
        }

        if !expectsUnreachable && node !== graph.entry && graph.edges(towards: node).isEmpty {
            Issue.record(
                """
                Found non-entry node that has no connections towards it: \(node.node)
                """,
                sourceLocation: sourceLocation
            )
        }

        if !expectsNonExitEndNodes && node !== graph.exit && graph.edges(from: node).isEmpty {
            Issue.record(
                """
                Found non-exit node that has no connections from it: \(node.node)
                """,
                sourceLocation: sourceLocation
            )
        }
    }
}
