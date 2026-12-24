extension Sequence {
    func asyncForEach<E>(_ closure: (Element) async throws(E) -> Void) async throws(E) {
        for element in self {
            try await closure(element)
        }
    }
}
