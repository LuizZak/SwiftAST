import Testing

@testable import SwiftAST

struct SyntaxNodeTests {
    @Test
    func isDescendent() {
        let root = TestSyntaxNode()
        let child = TestSyntaxNode()
        let unrelatedChild = TestSyntaxNode()
        let grandchild = TestSyntaxNode()
        root.addChild(child)
        child.addChild(grandchild)
        root.addChild(unrelatedChild)

        #expect(root.isDescendent(of: root))
        #expect(grandchild.isDescendent(of: root))
        #expect(grandchild.isDescendent(of: child))
        #expect(unrelatedChild.isDescendent(of: root))
        #expect(!grandchild.isDescendent(of: unrelatedChild))
    }

    @Test
    func firstAncestor() {
        let root = TestSyntaxNode()
        let child = OtherTestSyntaxNode()
        let grandChild = TestSyntaxNode()
        let grandGrandChild = SyntaxNode()
        root.addChild(child)
        child.addChild(grandChild)
        grandChild.addChild(grandGrandChild)

        #expect(grandGrandChild.firstAncestor(ofType: SyntaxNode.self) === grandChild)
        #expect(grandGrandChild.firstAncestor(ofType: OtherTestSyntaxNode.self) === child)
        #expect(grandGrandChild.firstAncestor(ofType: TestSyntaxNode.self) === grandChild)
        #expect(root.firstAncestor(ofType: OtherTestSyntaxNode.self) == nil)
        #expect(root.firstAncestor(ofType: SyntaxNode.self) == nil)
    }
}

class TestSyntaxNode: SyntaxNode {
    private var _children: [SyntaxNode] = []

    override var children: [SyntaxNode] {
        return _children
    }

    func addChild(_ child: SyntaxNode) {
        child.parent = self
        _children.append(child)
    }
}

class OtherTestSyntaxNode: SyntaxNode {
    private var _children: [SyntaxNode] = []

    override var children: [SyntaxNode] {
        return _children
    }

    func addChild(_ child: SyntaxNode) {
        child.parent = self
        _children.append(child)
    }
}
