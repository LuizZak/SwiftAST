/// Represents a Swift declaration attribute.
@SyntaxNodeActor
public struct DeclarationAttribute: @SyntaxNodeActor Equatable, @SyntaxNodeActor Hashable, @SyntaxNodeActor Codable, Sendable {
    /// The name of the attribute, minus the leading `@` sign.
    public var name: String

    /// The arguments for the attribute. Can be nil, if the attribute should have
    /// no arguments clause.
    public var arguments: [Argument]?

    public init(name: String, arguments: [Argument]? = nil) {
        self.name = name
        self.arguments = arguments
    }

    /// An argument in a declaration attribute.
    @SyntaxNodeActor
    public struct Argument: @SyntaxNodeActor Hashable, @SyntaxNodeActor Codable, @SyntaxNodeActor CustomStringConvertible, Sendable {
        public var label: String?
        public var value: Value

        public var isLabeled: Bool {
            label != nil
        }

        public var description: String {
            if let label {
                return "\(label): \(value)"
            } else {
                return value.description
            }
        }

        public init(label: String? = nil, value: DeclarationAttribute.Argument.Value) {
            self.label = label
            self.value = value
        }

        /// A value of a declaration attribute, either as an Expression syntax
        /// node or a raw sequence of tokens.
        @SyntaxNodeActor
        public enum Value: @SyntaxNodeActor Hashable, @SyntaxNodeActor Codable, @SyntaxNodeActor CustomStringConvertible, Sendable {
            case expression(Expression)
            case rawTokens(String)

            public var description: String {
                switch self {
                case .expression(let exp):
                    return exp.description

                case .rawTokens(let string):
                    return string
                }
            }

            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                let tag = try container.decode(Int.self, forKey: .tag)

                switch tag {
                case 0:
                    let expression = try container.decodeExpression(forKey: .payload)
                    self = .expression(expression)

                case 1:
                    let string = try container.decode(String.self, forKey: .payload)
                    self = .rawTokens(string)

                default:
                    throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "Unknown DeclarationAttribute.Value tag value \(tag)"))
                }
            }

            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)

                switch self {
                case .expression(let exp):
                    try container.encode(0, forKey: .tag)
                    try container.encodeExpression(exp, forKey: .payload)

                case .rawTokens(let string):
                    try container.encode(1, forKey: .tag)
                    try container.encode(string, forKey: .payload)
                }
            }

            enum CodingKeys: String, CodingKey {
                case tag
                case payload
            }
        }
    }
}

extension DeclarationAttribute: @SyntaxNodeActor CustomStringConvertible {
    public var description: String {
        if let arguments = arguments {
            return "@\(name)(\(arguments.map(\.description).joined(separator: ", ")))"
        }

        return "@\(name)"
    }
}

extension DeclarationAttribute: @SyntaxNodeActor ExpressibleByStringLiteral {
    /// Initializes an argument-less declaration attribute with a given string literal
    /// name.
    public init(stringLiteral value: StringLiteralType) {
        self.init(name: value)
    }
}

extension DeclarationAttribute.Argument {
    public static func unlabeled(_ exp: Expression) -> Self {
        return .init(label: nil, value: .expression(exp))
    }

    public static func unlabeled(raw: String) -> Self {
        return .init(label: nil, value: .rawTokens(raw))
    }

    public static func labeled(_ label: String, _ exp: Expression) -> Self {
        .init(label: label, value: .expression(exp))
    }

    public static func labeled(_ label: String, raw: String) -> Self {
        .init(label: label, value: .rawTokens(raw))
    }
}
