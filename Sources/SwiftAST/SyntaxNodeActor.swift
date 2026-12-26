/// Global actor used to isolate accesses to `SyntaxNode` class instances and
/// related types.
@globalActor
public actor SyntaxNodeActor {
    public static let shared = SyntaxNodeActor()
}
