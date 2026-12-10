/// A generic argument clause for a generic reference.
public struct GenericArgumentClause: Equatable, Hashable, Codable, Sendable, CustomStringConvertible {
    public var genericArguments: [GenericArgument]

    public var description: String {
        "<\(genericArguments.map(\.description).joined(separator: ", "))>"
    }

    public init(genericParameters: [GenericArgument]) {
        self.genericArguments = genericParameters
    }

    public enum GenericArgument: Equatable, Hashable, Codable, Sendable, CustomStringConvertible {
        case integerLiteral(Int)
        case type(SwiftType)

        public var description: String {
            switch self {
            case .integerLiteral(let literal):
                return literal.description

            case .type(let type):
                return type.description
            }
        }
    }
}

extension GenericArgumentClause: ExpressibleByArrayLiteral {
    public init(arrayLiteral elements: GenericArgument...) {
        self.init(genericParameters: elements)
    }
}

extension GenericArgumentClause.GenericArgument: ExpressibleByStringLiteral {
    /// Initializes a type argument that is a nominal type with a given string literal.
    public init(stringLiteral value: StringLiteralType) {
        self = .type(.typeName(value))
    }
}
