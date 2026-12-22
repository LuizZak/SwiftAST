import MiniLexer

/// Support for parsing of Swift type signatures into `SwiftType` structures.
public class SwiftTypeParser {
    private typealias Tokenizer = TokenizerLexer<FullToken<SwiftTypeToken>>

    /// Parses a Swift type from a given type string
    public static func parse(from string: String) throws -> SwiftType {
        var lexer = Lexer(input: string)

        let result = try parse(from: &lexer)

        if !lexer.isEof() {
            throw unexpectedTokenError(tokenizer: Tokenizer(lexer: lexer))
        }

        return result
    }

    /// Parses a Swift type from a given lexer
    ///
    /// Formal Swift type grammar:
    ///
    /// ```
    /// swift-type
    ///     : tuple
    ///     | block
    ///     | array
    ///     | dictionary
    ///     | inline-array
    ///     | type-identifier
    ///     | optional
    ///     | implicitly-unwrapped-optional
    ///     | protocol-composition
    ///     | metatype
    ///     | opaque
    ///     | boxed
    ///     | parameter-pack
    ///     ;
    ///
    /// tuple
    ///     : '(' tuple-element (',' tuple-element)* ')'
    ///     | '(' 'repeat' swift-type ')'
    ///     ;
    ///
    /// tuple-element
    ///     : swift-type
    ///     | identifier ':' swift-type
    ///     ;
    ///
    /// block
    ///     : arg-attribute-list? '(' block-argument-list '...'? ')' '->' swift-type ;
    ///
    /// array
    ///     : '[' type ']' ;
    ///
    /// dictionary
    ///     : '[' type ':' type ']' ;
    ///
    /// inline-array
    ///     : '[' signed-integer 'of' type ']' ;
    ///
    /// type-identifier
    ///     : swift-type '.' type-identifier
    ///     | identifier generic-argument-clause?
    ///     ;
    ///
    /// opaque
    ///     : 'some' swift-type ;
    ///
    /// boxed
    ///     : 'any' swift-type ;
    ///
    /// parameter-pack
    ///     : 'repeat' swift-type
    ///     | 'each' swift-type
    ///     ;
    ///
    /// generic-argument-clause
    ///     : '<' generic-argument-type (',' generic-argument-type)* '>'
    ///
    /// generic-argument-type
    ///     : signed-identifier
    ///     | swift-type
    ///     ;
    ///
    /// optional
    ///     : swift-type '?' ;
    ///
    /// implicitly-unwrapped-optional
    ///     : swift-type '!' ;
    ///
    /// protocol-composition
    ///     : type-identifier '&' type-identifier ('&' type-identifier)* ;
    ///
    /// meta-type
    ///     : swift-type '.' 'Type'
    ///     | swift-type '.' 'Protocol'
    ///     ;
    ///
    /// -- Block
    /// block-argument-list
    ///     : block-argument (',' block-argument)* ;
    ///
    /// block-argument
    ///     : (argument-label identifier? ':') arg-attribute-list? 'inout'? swift-type ;
    ///
    /// argument-label
    ///     : '_'
    ///     | identifier
    ///     ;
    ///
    /// arg-attribute-list
    ///     : attribute+
    ///     ;
    ///
    /// arg-attribute
    ///     : block-type-attribute
    ///     | '@' identifier
    ///     | '@' identifier '(' ..* ')'
    ///     ;
    ///
    /// -- Atoms
    /// identifier
    ///     : (letter | '_') (letter | '_' | digit)+ ;
    ///
    /// letter : [a-zA-Z] ;
    ///
    /// signed-integer : '-'? digit+ ;
    ///
    /// digit : [0-9] ;
    /// ```
    public static func parse(from lexer: inout Lexer) throws -> SwiftType {
        let tokenizer = Tokenizer(lexer: lexer)
        defer { lexer = tokenizer.lexer }
        let result = try parseType(tokenizer)
        return result
    }

    private static func parseType(_ tokenizer: Tokenizer) throws -> SwiftType {
        let type: SwiftType

        if tokenizer.tokenType(is: .identifier) {
            let ident = try parseNominalType(tokenizer)

            // Void type
            if ident == .typeName("Void") {
                type = .void
            } else if tokenizer.tokenType(is: .ampersand) {
                // Protocol type composition
                let prot
                    = try verifyProtocolCompositionTrailing(
                        after: [.nominal(ident)],
                        tokenizer: tokenizer
                    )

                type = .protocolComposition(prot)
            } else if tokenizer.tokenType(is: .period) {
                // Verify meta-type access
                var isMetatypeAccess = false

                let periodBT = tokenizer.backtracker()
                if tokenizer.consumeToken(ifTypeIs: .period) != nil {
                    // Backtrack out of this method, in case it's actually a metatype
                    // trailing
                    if let identifier = tokenizer.consumeToken(ifTypeIs: .identifier)?.value,
                        identifier == "Type" || identifier == "Protocol" {
                        isMetatypeAccess = true
                    }

                    periodBT.backtrack()
                }

                // Nested type
                if !isMetatypeAccess {
                    type = try parseNestedType(tokenizer, after: .nominal(ident))
                } else {
                    type = .nominal(ident)
                }
            } else {
                type = .nominal(ident)
            }
        } else if tokenizer.tokenType(is: .openBrace) {
            type = try parseArrayOrInlineArrayOrDictionary(tokenizer)
        } else if tokenizer.tokenType(is: .openParens) || tokenizer.tokenType(is: .at) {
            type = try parseTupleOrBlock(tokenizer)
        } else if tokenizer.tokenType(is: .some) {
            type = try parseOpaqueType(tokenizer)
        } else if tokenizer.tokenType(is: .any) {
            type = try parseBoxedType(tokenizer)
        } else if tokenizer.tokenType(is: .repeat) || tokenizer.tokenType(is: .each) {
            type = try parseParameterPack(tokenizer)
        } else {
            throw unexpectedTokenError(tokenizer: tokenizer)
        }

        return try verifyTrailing(after: type, tokenizer: tokenizer)
    }

    /// Parses a nominal identifier type.
    ///
    /// ```
    /// type-identifier
    ///     : swift-type '.' type-identifier
    ///     | identifier generic-argument-clause?
    ///     ;
    ///
    /// generic-argument-clause
    ///     : '<' swift-type (',' swift-type)* '>'
    /// ```
    private static func parseNominalType(_ tokenizer: Tokenizer) throws -> NominalSwiftType {
        let identifier = try tokenizer.advance(overTokenType: .identifier)

        // Attempt a generic type parse
        let type =
            try verifyGenericArgumentsTrailing(after: String(identifier.value),
                                               tokenizer: tokenizer)

        return type
    }

    /// Parses a protocol composition component.
    ///
    /// ```
    /// protocol-composition
    ///     : type-identifier '&' type-identifier ('&' type-identifier)* ;
    /// ```
    private static func parseProtocolCompositionComponent(_ tokenizer: Tokenizer) throws -> ProtocolCompositionComponent {
        // Nested type
        if let nested = nestedTypeCategory(at: tokenizer) {
            switch nested {
            case .nested:
                let base = try parseNominalType(tokenizer)
                let nested = try parseNestedType(tokenizer, after: .nominal(base))

                switch nested {
                case .nested(let nested):
                    return .nested(nested)
                default:
                    throw notProtocolComposableError(type: try parseType(tokenizer), tokenizer: tokenizer)
                }
            case .metatype:
                throw notProtocolComposableError(type: try parseType(tokenizer), tokenizer: tokenizer)
            }
        }

        // Nominal type
        let nominal = try parseNominalType(tokenizer)

        return .nominal(nominal)
    }

    /// Returns the category of a nesting at a given point of the provided lexer.
    /// Returns nil, in case no nested type was found to test for at all.
    private static func nestedTypeCategory(at tokenizer: Tokenizer) -> NestedTypeCategory? {
        let bt = tokenizer.backtracker()
        defer {
            bt.backtrack()
        }

        do {
            let base = try parseType(tokenizer)

            switch base {
            case .nested:
                return .nested
            case .metatype:
                return .metatype
            default:
                return nil
            }
        } catch {
            return nil
        }
    }

    private static func parseNestedType(_ tokenizer: Tokenizer, after base: SwiftType) throws -> SwiftType {
        var baseType: SwiftType = base

        repeat {
            let periodBT = tokenizer.backtracker()

            try tokenizer.advance(overTokenType: .period)

            do {
                // Check if the nesting is not actually a metatype access
                let identBT = tokenizer.backtracker()
                let ident = tokenizer.consumeToken(ifTypeIs: .identifier)?.value
                if ident == "Type" || ident == "Protocol" {
                    periodBT.backtrack()
                    break
                }

                identBT.backtrack()
            }

            let next = try parseNominalType(tokenizer)
            baseType = .nested(.init(base: base, nested: next))
        } while tokenizer.tokenType(is: .period)

        return baseType
    }

    /// Parses a protocol composition for an identifier type.
    ///
    /// ```
    /// protocol-composition
    ///     : type-identifier '&' type-identifier ('&' type-identifier)* ;
    /// ```
    private static func verifyProtocolCompositionTrailing(
        after types: [ProtocolCompositionComponent],
        tokenizer: Tokenizer
    ) throws -> ProtocolCompositionSwiftType {

        var types = types

        while tokenizer.consumeToken(ifTypeIs: .ampersand) != nil {
            // If we find a parenthesis, unwrap the tuple (if it's a tuple) and
            // check if all its inner types are nominal, then it's a composable
            // type.
            if tokenizer.tokenType(is: .openParens) {
                let toParens = tokenizer.backtracker()

                let type = try parseType(tokenizer)
                switch type {

                case .nominal(let nominal):
                    types.append(.nominal(nominal))

                case .nested(let nested):
                    types.append(.nested(nested))

                case .protocolComposition(let list):
                    types.append(contentsOf: list)

                default:
                    toParens.backtrack()

                    throw notProtocolComposableError(type: type, tokenizer: tokenizer)
                }
            } else {
                types.append(try parseProtocolCompositionComponent(tokenizer))
            }
        }

        return .fromCollection(types)
    }

    /// Parses a generic argument clause.
    ///
    /// ```
    /// generic-argument-clause
    ///     : '<' swift-type (',' swift-type)* '>'
    /// ```
    private static func verifyGenericArgumentsTrailing(
        after typeName: String,
        tokenizer: Tokenizer
    ) throws -> NominalSwiftType {

        guard tokenizer.consumeToken(ifTypeIs: .openBracket) != nil else {
            return .typeName(typeName)
        }

        var types: [GenericArgumentSwiftType] = []

        repeat {
            types.append(try parseGenericArgument(tokenizer))
        } while !tokenizer.isEof && tokenizer.consumeToken(ifTypeIs: .comma) != nil

        try tokenizer.advance(overTokenType: .closeBracket)

        return .generic(typeName, parameters: .fromCollection(types))
    }

    /// Parses a generic argument type
    ///
    /// ```
    /// generic-argument-type
    ///     : signed-integer
    ///     | swift-type
    ///     ;
    /// ```
    private static func parseGenericArgument(_ tokenizer: Tokenizer) throws -> GenericArgumentSwiftType {
        if let integer = tokenizer.consumeToken(ifTypeIs: .signedInteger), let value = Int(integer.value) {
            return .literal(value)
        }

        return .type(try parseType(tokenizer))
    }

    /// Parses an array, inline array, or dictionary type.
    ///
    /// ```
    /// array
    ///     : '[' type ']' ;
    ///
    /// inline-array
    ///     : '[' signed-integer 'of' type ']' ;
    ///
    /// dictionary
    ///     : '[' type ':' type ']' ;
    /// ```
    private static func parseArrayOrInlineArrayOrDictionary(_ tokenizer: Tokenizer) throws -> SwiftType {
        try tokenizer.advance(overTokenType: .openBrace)

        if let count = tokenizer.consumeToken(ifTypeIs: .signedInteger), let intCount = Int(count.value) {
            let ident = try tokenizer.advance(overTokenType: .identifier)
            if ident.value != "of" {
                throw expectedOfTokenError(tokenizer: tokenizer)
            }

            let type = try parseType(tokenizer)

            try tokenizer.advance(overTokenType: .closeBrace)

            return .inlineArray(count: intCount, type)
        }

        let type1 = try parseType(tokenizer)
        var type2: SwiftType?

        if tokenizer.tokenType(is: .colon) {
            tokenizer.consumeToken(ifTypeIs: .colon)

            type2 = try parseType(tokenizer)
        }

        try tokenizer.advance(overTokenType: .closeBrace)

        if let type2 = type2 {
            return .dictionary(key: type1, value: type2)
        }

        return .array(type1)
    }

    /// Parses an opaque type.
    ///
    /// ```
    /// opaque
    ///     : 'some' type ;
    /// ```
    private static func parseOpaqueType(_ tokenizer: Tokenizer) throws -> SwiftType {
        try tokenizer.advance(overTokenType: .some)

        let type = try parseType(tokenizer)

        return .opaque(type)
    }

    /// Parses a boxed type.
    ///
    /// ```
    /// boxed
    ///     : 'any' type ;
    /// ```
    private static func parseBoxedType(_ tokenizer: Tokenizer) throws -> SwiftType {
        try tokenizer.advance(overTokenType: .any)

        let type = try parseType(tokenizer)

        return .boxed(type)
    }

    /// Parses a parameter pack type.
    ///
    /// ```
    /// parameter-pack
    ///     : 'repeat' swift-type
    ///     | 'each' swift-type
    ///     ;
    /// ```
    private static func parseParameterPack(_ tokenizer: Tokenizer) throws -> SwiftType {
        if tokenizer.consumeToken(ifTypeIs: .repeat) != nil {
            let type = try parseType(tokenizer)

            return .parameterPack(.repeat(type))
        } else {
            try tokenizer.advance(overTokenType: .each)

            let type = try parseType(tokenizer)

            return .parameterPack(.each(type))
        }
    }

    /// Parses a tuple or block type
    ///
    /// ```
    /// tuple
    ///     : '(' tuple-element (',' tuple-element)* ')
    ///     | '(' 'repeat' swift-type ')'
    ///     ;
    ///
    /// tuple-element
    ///     : swift-type
    ///     | identifier ':' swift-type
    ///     ;
    ///
    /// block
    ///     : arg-attribute-list? '(' block-argument-list '...'? ')' '->' swift-type ;
    ///
    /// block-argument-list
    ///     : block-argument (',' block-argument)* ;
    ///
    /// block-argument
    ///     : (argument-label identifier? ':') arg-attribute-list? 'inout'? swift-type ;
    ///
    /// argument-label
    ///     : '_'
    ///     | identifier
    ///     ;
    ///
    /// arg-attribute-list
    ///     : attribute+
    ///     ;
    ///
    /// arg-attribute
    ///     : block-type-attribute
    ///     | '@' identifier
    ///     | '@' identifier '(' ..* ')'
    ///     ;
    /// ```
    private static func parseTupleOrBlock(_ tokenizer: Tokenizer) throws -> SwiftType {
        var attributes: [BlockTypeAttribute] = []

        func verifyAndSkipAnnotations() throws {
            if let attr = verifyBlockTypeAttribute(tokenizer: tokenizer) {
                attributes.append(attr)

                // Check for another attribute
                try verifyAndSkipAnnotations()
                return
            }

            guard tokenizer.consumeToken(ifTypeIs: .at) != nil else {
                return
            }

            try tokenizer.advance(overTokenType: .identifier)

            // Check for parenthesis on the annotation by detecting an open parens
            // with no whitespace right after the annotation identifier
            if tokenizer.lexer.safeIsNextChar(equalTo: "(") && tokenizer.consumeToken(ifTypeIs: .openParens) != nil {
                while !tokenizer.isEof && !tokenizer.tokenType(is: .closeParens) {
                    try tokenizer.advance(overTokenType: tokenizer.tokenType())
                }

                try tokenizer.advance(overTokenType: .closeParens)
            }

            // Check for another attribute
            try verifyAndSkipAnnotations()
        }

        func flushAnnotations() -> [BlockTypeAttribute] {
            defer { attributes.removeAll() }
            return attributes
        }

        var returnType: SwiftType
        var parameters: [(String?, SwiftType)] = []
        var expectsBlock = false

        try verifyAndSkipAnnotations()
        let funcAttributes = flushAnnotations()

        try tokenizer.advance(overTokenType: .openParens)

        while !tokenizer.tokenType(is: .closeParens) {
            // Inout label
            var expectsType = false

            if tokenizer.consumeToken(ifTypeIs: .inout) != nil {
                expectsType = true
            }

            // Attributes
            if tokenizer.tokenType(is: .at) {
                expectsType = true
            }

            var label: String?

            // If we see an 'inout', skip identifiers and force a parameter type
            // to be read
            if !expectsType {
                // Check if we're handling a label
                let hasSingleLabel: Bool = tokenizer.backtracking {
                    tokenizer.consumeToken(ifTypeIs: .identifier) != nil
                        && tokenizer.consumeToken(ifTypeIs: .colon) != nil
                }
                let hasDoubleLabel: Bool = tokenizer.backtracking {
                    tokenizer.consumeToken(ifTypeIs: .identifier) != nil
                        && tokenizer.consumeToken(ifTypeIs: .identifier) != nil
                        && tokenizer.consumeToken(ifTypeIs: .colon) != nil
                }

                if hasSingleLabel {
                    label = (tokenizer.consumeToken(ifTypeIs: .identifier)?.value).map(String.init)
                    tokenizer.consumeToken(ifTypeIs: .colon)
                } else if hasDoubleLabel {
                    tokenizer.consumeToken(ifTypeIs: .identifier)
                    tokenizer.consumeToken(ifTypeIs: .identifier)
                    tokenizer.consumeToken(ifTypeIs: .colon)
                }
            }

            // Inout label
            if tokenizer.consumeToken(ifTypeIs: .inout) != nil {
                if expectsType {
                    throw unexpectedTokenError(tokenizer: tokenizer)
                }
            }

            let type = try parseType(tokenizer)

            // Verify ellipsis for variadic parameter
            if tokenizer.consumeToken(ifTypeIs: .ellipsis) != nil {
                parameters.append((label, .array(type)))

                expectsBlock = true
                break
            }

            parameters.append((label, type))

            // Expect either a new type or a closing parens to finish off this
            // parameter list
            if tokenizer.consumeToken(ifTypeIs: .comma) == nil && !tokenizer.tokenType(is: .closeParens) {
                throw unexpectedTokenError(tokenizer: tokenizer)
            }
        }

        try tokenizer.advance(overTokenType: .closeParens)

        // It's a block if if features a function arrow afterwards...
        if tokenizer.consumeToken(ifTypeIs: .functionArrow) != nil {
            returnType = try parseType(tokenizer)

            return .block(returnType: returnType, parameters: parameters.map { $0.1 }, attributes: Set(funcAttributes))
        } else if expectsBlock {
            throw expectedBlockType(tokenizer: tokenizer)
        }

        // ...otherwise it is a tuple

        // Check for protocol compositions (types must be all nominal)
        if tokenizer.tokenType(is: .ampersand) {
            if parameters.count != 1 {
                throw unexpectedTokenError(tokenizer: tokenizer)
            }

            switch parameters[0].1 {
            case .nominal(let nominal):
                let prot =
                    try verifyProtocolCompositionTrailing(
                        after: [.nominal(nominal)],
                        tokenizer: tokenizer
                    )

                return .protocolComposition(prot)

            case .nested(let nested):
                let prot =
                    try verifyProtocolCompositionTrailing(
                        after: [.nested(nested)],
                        tokenizer: tokenizer
                    )

                return .protocolComposition(prot)

            case .protocolComposition(let composition):
                let prot =
                    try verifyProtocolCompositionTrailing(
                        after: Array(composition),
                        tokenizer: tokenizer
                    )

                return .protocolComposition(prot)

            default:
                throw notProtocolComposableError(type: parameters[0].1, tokenizer: tokenizer)
            }
        }

        if parameters.isEmpty {
            return .tuple(.empty)
        }

        if parameters.count == 1, case .parameterPack(.parameterPackExpansion(let inner)) = parameters[0].1 {
            return .tuple(.parameterPackExpansion(inner))
        }

        if parameters.count == 1 {
            return parameters[0].1
        }

        return .tuple(TupleSwiftType.types(.fromCollection(parameters.map {
            if let label = $0.0 {
                return .labeled(label, $0.1)
            }

            return .unlabeled($0.1)
        })))
    }

    /// Attempts to parse a block type attribute from the given lexer.
    /// If lexing fails, the lexer is backtracked and nil is returned.
    ///
    /// ```
    /// block-type-attribute
    ///     : autoclosure-attribute
    ///     | escaping-attribute
    ///     | convention-attribute
    ///     ;
    ///
    /// autoclosure-attribute
    ///     : '@' 'autoclosure'
    ///     ;
    ///
    /// escaping-attribute
    ///     : '@' 'escaping'
    ///     ;
    ///
    /// convention-attribute
    ///     : '@' 'convention' '(' convention-type ')'
    ///
    /// convention-type
    ///     : 'c'
    ///     | 'block'
    ///     | 'swift'
    ///     ;
    /// ```
    private static func verifyBlockTypeAttribute(tokenizer: Tokenizer) -> BlockTypeAttribute? {
        let backtracker = tokenizer.backtracker()

        do {
            try tokenizer.advance(overTokenType: .at)

            switch try tokenizer.advance(overTokenType: .identifier).value {
            case "autoclosure":
                let attribute = BlockTypeAttribute.autoclosure
                // Check for a '(' immediately after the attribute name
                if tokenizer.lexer.safeIsNextChar(equalTo: "(") {
                    backtracker.backtrack()
                    return nil
                }

                return attribute

            case "escaping":
                let attribute = BlockTypeAttribute.escaping

                // Check for a '(' immediately after the attribute name
                if tokenizer.lexer.safeIsNextChar(equalTo: "(") {
                    backtracker.backtrack()
                    return nil
                }

                return attribute

            case "convention":
                try tokenizer.advance(overTokenType: .openParens)

                let ident = try tokenizer.advance(overTokenType: .identifier).value

                try tokenizer.advance(overTokenType: .closeParens)

                switch ident {
                case "c":
                    return .convention(.c)

                case "block":
                    return .convention(.block)

                case "swift":
                    // Although 'swift' is a valid block convention, by default
                    // all blocks are swift convention unless otherwise stated,
                    // so simply return as no convention block and parsing will
                    // default to a swift block
                    backtracker.backtrack()

                default:
                    backtracker.backtrack()
                }

            default:
                backtracker.backtrack()
            }
        } catch {
            backtracker.backtrack()
        }

        return nil
    }

    private static func verifyTrailing(after type: SwiftType, tokenizer: Tokenizer) throws -> SwiftType {
        // Meta-type / nested type
        if tokenizer.consumeToken(ifTypeIs: .period) != nil {
            let bt = tokenizer.backtracker()

            guard let ident = tokenizer.consumeToken(ifTypeIs: .identifier)?.value else {
                throw unexpectedTokenError(tokenizer: tokenizer)
            }

            if ident == "Type" || ident == "Protocol" {
                return try verifyTrailing(after: .metatype(for: type), tokenizer: tokenizer)
            }

            bt.backtrack()

            let nominal = try parseNominalType(tokenizer)

            return try verifyTrailing(after: .nested(.init(base: type, nested: nominal)), tokenizer: tokenizer)
        }

        // Optional
        if tokenizer.consumeToken(ifTypeIs: .questionMark) != nil {
            return try verifyTrailing(after: .optional(type), tokenizer: tokenizer)
        }

        // Implicitly unwrapped optional
        if tokenizer.consumeToken(ifTypeIs: .exclamationMark) != nil {
            return try verifyTrailing(after: .implicitUnwrappedOptional(type), tokenizer: tokenizer)
        }

        return type
    }

    private static func expectedMetatypeError(tokenizer: Tokenizer) -> Error {
        let index = indexOn(tokenizer: tokenizer)
        return .expectedMetatype(index)
    }

    private static func expectedBlockType(tokenizer: Tokenizer) -> Error {
        let index = indexOn(tokenizer: tokenizer)
        return .expectedBlockType(index)
    }

    private static func unexpectedTokenError(tokenizer: Tokenizer) -> Error {
        let index = indexOn(tokenizer: tokenizer)
        return .unexpectedToken(tokenizer.token().tokenType.tokenString, index)
    }

    private static func expectedOfTokenError(tokenizer: Tokenizer) -> Error {
        let index = indexOn(tokenizer: tokenizer)
        return .expectedOfToken(index)
    }

    private static func notProtocolComposableError(type: SwiftType, tokenizer: Tokenizer) -> Error {
        let index = indexOn(tokenizer: tokenizer)
        return .notProtocolComposable(type, index)
    }

    private static func indexOn(tokenizer: Tokenizer) -> Int {
        let input = tokenizer.lexer.inputString
        return input.distance(from: input.startIndex, to: tokenizer.lexer.inputIndex)
    }

    /// Category for a nested type expression
    ///
    /// - nested: A proper nested type, e.g. `TypeA.TypeB`
    /// - metatype: A meta-type access, e.g. `TypeA.Type` or `TypeB.Protocol`
    private enum NestedTypeCategory {
        case nested
        case metatype
    }

    public enum Error: Swift.Error, CustomStringConvertible {
        case invalidType
        case expectedMetatype(Int)
        case expectedBlockType(Int)
        case notProtocolComposable(SwiftType, Int)
        case unexpectedToken(String, Int)
        case expectedOfToken(Int)

        public var description: String {
            switch self {
            case .invalidType:
                return "Invalid Swift type signature"

            case .expectedBlockType(let offset):
                return "Expected block type at column \(offset + 1)"

            case .expectedMetatype(let offset):
                return "Expected .Type or .Protocol metatype at column \(offset + 1)"

            case let .notProtocolComposable(type, offset):
                return """
                    Found protocol composition, but type \(type) is not composable \
                    on composition '&' at column \(offset + 1)
                    """
            case let .unexpectedToken(token, offset):
                return "Unexpected token '\(token)' at column \(offset + 1)"

            case let .expectedOfToken(offset):
                return "Expected 'of' at column \(offset + 1)"
            }
        }
    }
}

enum SwiftTypeToken: String, TokenProtocol {
    private static let identifierLexer = (.letter | "_") + (.letter | "_" | .digit)*
    private static let signedIntegerLexer = ["-"] + .digit+

    public static let eofToken: SwiftTypeToken = .eof

    case openParens = "("
    case closeParens = ")"
    case period = "."
    case ellipsis = "..."
    case functionArrow = "->"
    /// An arbitrary identifier token
    case identifier
    /// A signed integer constant
    case signedInteger
    case `inout`
    case some
    case any
    case `repeat`
    case each
    case questionMark = "?"
    case exclamationMark = "!"
    case colon = ":"
    case ampersand = "&"
    case openBrace = "["
    case closeBrace = "]"
    case openBracket = "<"
    case closeBracket = ">"
    case at = "@"
    case comma = ","
    case eof = ""

    public var tokenString: String {
        rawValue
    }

    public func length(in lexer: Lexer) -> Int {
        switch self {
        case .openParens, .closeParens, .period, .questionMark, .exclamationMark,
             .colon, .ampersand, .openBrace, .closeBrace, .openBracket,
             .closeBracket, .comma, .at:
            return 1

        case .functionArrow:
            return 2

        case .ellipsis, .any:
            return 3

        case .some, .each:
            return 4

        case .inout:
            return 5

        case .repeat:
            return 6

        case .identifier:
            return SwiftTypeToken.identifierLexer.maximumLength(in: lexer) ?? 0

        case .signedInteger:
            return SwiftTypeToken.signedIntegerLexer.maximumLength(in: lexer) ?? 0

        case .eof:
            return 0
        }
    }

    public static func tokenType(at lexer: Lexer) -> SwiftTypeToken? {
        var lexer = lexer

        do {
            let next = try lexer.peek()

            // Single character tokens
            switch next {
            case "(":
                return .openParens

            case ")":
                return .closeParens

            case ".":
                if lexer.checkNext(matches: "...") {
                    return .ellipsis
                }

                return .period

            case "?":

                return .questionMark
            case "!":

                return .exclamationMark
            case ":":

                return .colon
            case "&":

                return .ampersand
            case "[":

                return .openBrace
            case "]":

                return .closeBrace
            case "<":

                return .openBracket
            case ">":

                return .closeBracket
            case "@":

                return .at
            case ",":
                return .comma

            case "-":
                if try lexer.peekForward() == ">" {
                    try lexer.advanceLength(2)

                    return .functionArrow
                }

                let numberRule = GrammarRule.oneOrMore(.digit)
                if numberRule.passes(in: lexer) {
                    return .signedInteger
                }

            default:
                break
            }

            // Identifier
            if identifierLexer.passes(in: lexer) {
                // Check it's not actually a keyword
                let ident = try lexer.withTemporaryIndex { try identifierLexer.consume(from: &$0) }

                switch ident {
                case "inout":
                    return .inout

                case "some":
                    return .some

                case "any":
                    return .any

                case "repeat":
                    return .repeat

                case "each":
                    return .each

                default:
                    return .identifier
                }
            }

            // Signed integer
            if signedIntegerLexer.passes(in: lexer) {
                return .signedInteger
            }

            return nil
        } catch {
            return nil
        }
    }
}

private extension SwiftType {
    func withAttributes(_ attributes: [BlockTypeAttribute]) -> SwiftType {
        switch self {
        case .block(let blockType):
            return .block(
                returnType: blockType.returnType,
                parameters: blockType.parameters,
                attributes: blockType.attributes.union(attributes)
            )

        default:
            return self
        }
    }
}
