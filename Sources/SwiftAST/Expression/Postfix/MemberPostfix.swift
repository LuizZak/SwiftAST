/// `<base>.<member>`/`<base>.<member>(<arg-names>)`/`<base>.<member><generic-arguments>`/`<base>.<member><generic-arguments>(<arg-names>)`
public final class MemberPostfix: Postfix {
    public let name: String
    public let genericArguments: GenericArgumentClause?
    public let argumentNames: [ArgumentName]?

    public override var description: String {
        var result = "\(super.description).\(name)"

        if let genericArguments {
            result += genericArguments.description
        }
        if let argumentNames {
            result += "(\(argumentNames.map(\.description).joined()))"
        }

        return result
    }

    public init(name: String, genericArguments: GenericArgumentClause?, argumentNames: [ArgumentName]?) {
        self.name = name
        self.genericArguments = genericArguments
        self.argumentNames = argumentNames

        super.init()
    }

    public required convenience init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        try self.init(
            name: container.decode(String.self, forKey: .name),
            genericArguments: container.decodeIfPresent(GenericArgumentClause.self, forKey: .genericArguments),
            argumentNames: container.decodeIfPresent([ArgumentName].self, forKey: .argumentNames)
        )
    }

    public override func copy() -> MemberPostfix {
        MemberPostfix(name: name, genericArguments: genericArguments, argumentNames: argumentNames).copyTypeAndMetadata(from: self)
    }

    public override func isEqual(to other: Postfix) -> Bool {
        switch other {
        case let rhs as MemberPostfix:
            return self == rhs
        default:
            return false
        }
    }

    public override func hash(into hasher: inout Hasher) {
        super.hash(into: &hasher)

        hasher.combine(name)
        hasher.combine(genericArguments)
        hasher.combine(argumentNames)
    }

    public override func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(name, forKey: .name)
        try container.encodeIfPresent(genericArguments, forKey: .genericArguments)
        try container.encodeIfPresent(argumentNames, forKey: .argumentNames)

        try super.encode(to: container.superEncoder())
    }

    public static func == (lhs: MemberPostfix, rhs: MemberPostfix) -> Bool {
        if lhs === rhs {
            return true
        }

        return lhs.optionalAccessKind == rhs.optionalAccessKind
            && lhs.name == rhs.name
            && lhs.genericArguments == rhs.genericArguments
            && lhs.argumentNames == rhs.argumentNames
    }

    public struct ArgumentName: Equatable, Hashable, Codable, CustomStringConvertible, Sendable {
        public var identifier: String

        public var description: String {
            "\(identifier):"
        }

        public init(identifier: String) {
            self.identifier = identifier
        }
    }

    private enum CodingKeys: String, CodingKey {
        case name
        case genericArguments
        case argumentNames
    }
}
public extension Postfix {
    static func member(_ name: String) -> MemberPostfix {
        MemberPostfix(name: name, genericArguments: nil, argumentNames: nil)
    }

    static func member(_ name: String, genericArguments: GenericArgumentClause, argumentNames: [MemberPostfix.ArgumentName]) -> MemberPostfix {
        MemberPostfix(name: name, genericArguments: genericArguments, argumentNames: argumentNames)
    }

    static func member(_ name: String, argumentNames: [MemberPostfix.ArgumentName]) -> MemberPostfix {
        MemberPostfix(name: name, genericArguments: nil, argumentNames: argumentNames)
    }

    @inlinable
    var asMember: MemberPostfix? {
        self as? MemberPostfix
    }

    @inlinable
    var isMember: Bool {
        asMember != nil
    }
}
// Helper casting getter extensions to postfix expression
public extension PostfixExpression {
    @inlinable
    var member: MemberPostfix? {
        op as? MemberPostfix
    }

    @inlinable
    var isMember: Bool {
        member != nil
    }
}
