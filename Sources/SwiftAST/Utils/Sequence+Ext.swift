extension Sequence {
    func asyncForEach<E>(_ closure: @Sendable (Element) async throws(E) -> Void) async throws(E) {
        for element in self {
            try await closure(element)
        }
    }

    func asyncMap<E, R>(_ transformer: @Sendable (Element) async throws(E) -> R) async throws(E) -> [R] {
        var result: [R] = []

        for element in self {
            result.append(try await transformer(element))
        }

        return result
    }
}
