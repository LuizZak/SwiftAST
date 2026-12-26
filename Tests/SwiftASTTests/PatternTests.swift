import Foundation
import Testing

@testable import SwiftAST

struct PatternTests {
    @Test
    func valueBindingPattern_defaultConstantValue() {
        let sut = Pattern.valueBindingPattern(.identifier("a"))

        #expect(sut == .valueBindingPattern(constant: true, .identifier("a")))
    }

    @Test
    func subExpressions() {
        #expect(Pattern.identifier("a").subExpressions == [])
        #expect(Pattern.wildcard().subExpressions == [])
        #expect(Pattern.expression(.identifier("a")).subExpressions == [
                .identifier("a"),
            ])
        #expect(Pattern.tuple([Pattern.expression(.identifier("a")), Pattern.expression(.identifier("b"))]).subExpressions == [
                .identifier("a"),
                .identifier("b"),
            ])
        #expect(Pattern.asType(Pattern.expression(.identifier("a")), .void).subExpressions == [
                .identifier("a"),
            ])
    }

    @Test
    func subPatternAt() {
        let pattern = SwiftAST.Pattern.tuple([
            .identifier("a"),
            .tuple([.identifier("b"), .identifier("c")]),
            .asType(.identifier("a"), .any),
        ])

        #expect(pattern.subPattern(at: .self) == pattern)
        #expect(pattern.subPattern(at: .tuple(index: 0, pattern: .self)) == .identifier("a"))
        #expect(pattern.subPattern(at: .tuple(index: 1, pattern: .tuple(index: 0, pattern: .self))) == .identifier("b"))
        #expect(pattern.subPattern(at: .tuple(index: 1, pattern: .tuple(index: 1, pattern: .self))) == .identifier("c"))
        #expect(pattern.subPattern(at: .tuple(index: 2, pattern: .self)) == .asType(.identifier("a"), .any))
        #expect(pattern.subPattern(at: .tuple(index: 2, pattern: .asType(pattern: .self))) == .identifier("a"))
    }

    @Test
    func failedSubPatternAt() {
        let pattern = SwiftAST.Pattern.tuple([
            .identifier("a"),
            .tuple([.identifier("b"), .identifier("c")]),
        ])

        #expect(pattern.subPattern(at: .tuple(index: 0, pattern: .tuple(index: 0, pattern: .self))) == nil)
        #expect(pattern.subPattern(at: .tuple(index: 1, pattern: .tuple(index: 3, pattern: .self))) == nil)
    }

    @Test
    func serialize() throws {
        assertSerializeRoundabout(.identifier("a"))
        assertSerializeRoundabout(.tuple([.identifier("a")]))
        assertSerializeRoundabout(.expression(.constant(true)))
        assertSerializeRoundabout(.asType(.identifier("a"), .int))
        assertSerializeRoundabout(.valueBindingPattern(constant: true, .identifier("a")))
        assertSerializeRoundabout(.valueBindingPattern(constant: false, .identifier("b")))
    }
}

// MARK: - Test internals

private func assertSerializeRoundabout(
    _ sut: SwiftAST.Pattern,
    sourceLocation: SourceLocation = #_sourceLocation
) {
    do {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()

        let data = try encoder.encode(sut)
        let decodedSut = try decoder.decode(Pattern.self, from: data)

        #expect(sut == decodedSut, sourceLocation: sourceLocation)
    } catch {
        Issue.record("Unexpected error: \(error)", sourceLocation: sourceLocation)
    }
}
