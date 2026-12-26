import Foundation
import Testing
import SwiftAST

struct SwiftTypeParserTests {
    @Test
    func parseIdentifierType() throws {
        try #expect(SwiftTypeParser.parse(from: "Type") == SwiftType.typeName("Type"))
    }

    @Test
    func parseOptionalIdentifierType() throws {
        try #expect(SwiftTypeParser.parse(from: "Type?") == SwiftType.optional(.typeName("Type")))
    }

    @Test
    func parseOptionalImplicitlyUnwrappedOptionalIdentifierType() throws {
        try #expect(SwiftTypeParser.parse(from: "Type?!") == SwiftType.implicitUnwrappedOptional(.optional(.typeName("Type"))))
    }

    @Test
    func nestedType() throws {
        try #expect(SwiftTypeParser.parse(from: "Type1.Type2") == SwiftType.typeName("Type1").nested("Type2"))
        try #expect(SwiftTypeParser.parse(from: "[Type1].Type2") == SwiftType.array(.typeName("Type1")).nested("Type2"))
        try #expect(SwiftTypeParser.parse(from: "[Type1].Type2.Type3") == SwiftType.array(.typeName("Type1")).nested("Type2").nested("Type3"))
    }

    @Test
    func parseEmptyTuple() throws {
        try #expect(SwiftTypeParser.parse(from: "()") == SwiftType.void)
    }

    @Test
    func parseTupleType() throws {
        try #expect(SwiftTypeParser.parse(from: "(Type1, Type2)") == SwiftType.tuple([
                    .typeName("Type1"),
                    .typeName("Type2"),
                ]))
    }

    @Test
    func parseTupleInTupleType() throws {
        try #expect(SwiftTypeParser.parse(from: "((Type1, Type2), (Type3, Type4))") == SwiftType.tuple([
                .tuple([.typeName("Type1"), .typeName("Type2")]),
                .tuple([.typeName("Type3"), .typeName("Type4")]),
            ]))
    }

    @Test
    func parseTupleTypeWithLabels() throws {
        try #expect(SwiftTypeParser.parse(from: "(label1: Type1, label2: Type2)") == SwiftType.tuple(.types([.labeled("label1", "Type1"), .labeled("label2", "Type2")])))
    }

    @Test
    func parseBlockType() throws {
        try #expect(SwiftTypeParser.parse(from: "(Type1) -> Type2") == SwiftType.swiftBlock(
                returnType: .typeName("Type2"),
                parameters: [.typeName("Type1")]
            ))
    }

    @Test
    func parseBlockWithParameterLabels() throws {
        try #expect(SwiftTypeParser.parse(from: "(_ param: Type1, param2: Type2) -> Type2") == SwiftType.swiftBlock(
                returnType: .typeName("Type2"),
                parameters: [
                    .typeName("Type1"),
                    .typeName("Type2"),
                ]
            ))
    }

    @Test
    func parseBlockArgumentWithInOut() throws {
        try #expect(SwiftTypeParser.parse(from: "(inout Type1) -> Type2") == SwiftType.swiftBlock(
                returnType: .typeName("Type2"),
                parameters: [.typeName("Type1")]
            ))
    }

    @Test
    func parseBlockArgumentWithInOutAndParameterName() throws {
        try #expect(SwiftTypeParser.parse(from: "(name: inout Type1) -> Type2") == SwiftType.swiftBlock(
                returnType: .typeName("Type2"),
                parameters: [.typeName("Type1")]
            ))
    }

    @Test
    func parseBlockArgumentWithInOutAndParameterNameAndLabel() throws {
        try #expect(SwiftTypeParser.parse(from: "(label name: inout Type1) -> Type2") == SwiftType.swiftBlock(
                returnType: .typeName("Type2"),
                parameters: [.typeName("Type1")]
            ))
    }

    @Test
    func parseOptionalBlock() throws {
        try #expect(SwiftTypeParser.parse(from: "(() -> ())?") == SwiftType.optional(.swiftBlock(returnType: .void)))
    }

    @Test
    func parseBlockTypeWithAttributes() throws {
        try #expect(SwiftTypeParser.parse(from: "@convention(c) () -> ()") == SwiftType.block(
                returnType: .void,
                attributes: [.convention(.c)]
            ))

        try #expect(SwiftTypeParser.parse(from: "@convention(block) () -> ()") == SwiftType.block(
                returnType: .void,
                attributes: [.convention(.block)]
            ))

        try #expect(SwiftTypeParser.parse(from: "@convention(swift) () -> ()") == SwiftType.swiftBlock(
                returnType: .void
            ))

        try #expect(SwiftTypeParser.parse(from: "@autoclosure () -> ()") == SwiftType.block(
                returnType: .void,
                attributes: [.autoclosure]
            ))

        try #expect(SwiftTypeParser.parse(from: "@escaping () -> ()") == SwiftType.block(
                returnType: .void,
                attributes: [.escaping]
            ))
    }

    @Test
    func parseBlockTypeWithParameterAnnotation() throws {
        try #expect(SwiftTypeParser.parse(from: "(@escaping () -> ()) -> ()") == SwiftType.swiftBlock(
                returnType: .void,
                parameters: [
                    .block(
                        returnType: .void,
                        attributes: [.escaping]
                    )
                ]
            ))

        try #expect(SwiftTypeParser.parse(from: "(@convention(c) () -> ()) -> ()") == SwiftType.swiftBlock(
                returnType: .void,
                parameters: [
                    .block(
                        returnType: .void,
                        attributes: [.convention(.c)]
                    )
                ]
            ))

        try #expect(SwiftTypeParser.parse(from: "(@autoclosure () -> ()) -> ()") == SwiftType.swiftBlock(
                returnType: .void,
                parameters: [
                    .block(
                        returnType: .void,
                        attributes: [.autoclosure]
                    )
                ]
            ))

        try #expect(SwiftTypeParser.parse(from: "(@escaping () -> (), @autoclosure () -> Void) -> ()") == SwiftType.swiftBlock(
                returnType: .void,
                parameters: [
                    .block(
                        returnType: .void,
                        attributes: [.escaping]
                    ),
                    .block(
                        returnType: .void,
                        attributes: [.autoclosure]
                    ),
                ]
            ))
    }

    @Test
    func parseBlockTypeWithParameterAnnotationAfterParameterName() throws {
        try #expect(SwiftTypeParser.parse(from: "(name: @escaping (Int) -> ()) -> ()") == SwiftType.swiftBlock(
                returnType: .void,
                parameters: [
                    .block(
                        returnType: .void,
                        parameters: [.int],
                        attributes: [.escaping]
                    )
                ]
            ))
    }

    @Test
    func parseBlockTypeWithParameterAnnotationAfterParameterLabel() throws {
        try #expect(SwiftTypeParser.parse(from: "(_ label: @escaping (Int) -> ()) -> ()") == SwiftType.swiftBlock(
                returnType: .void,
                parameters: [
                    .block(
                        returnType: .void,
                        parameters: [.int],
                        attributes: [.escaping]
                    )
                ]
            ))
    }

    @Test
    func parseBlockTypeWithParameterAnnotationAfterInout() throws {
        try #expect(SwiftTypeParser.parse(from: "(inout @escaping (Int) -> ()) -> ()") == SwiftType.swiftBlock(
                returnType: .void,
                parameters: [
                    .block(
                        returnType: .void,
                        parameters: [.int],
                        attributes: [.escaping]
                    )
                ]
            ))
    }

    @Test
    func parseBlockTypeWithParameterAnnotationWithParenthesis() throws {
        try #expect(SwiftTypeParser.parse(from: "(@escaping(abc) (Int) -> ()) -> ()") == SwiftType.swiftBlock(
                returnType: .void,
                parameters: [.swiftBlock(returnType: .void, parameters: [.int])]
            ))
    }

    @Test
    func parseBlockTypeWithMultipleParameterAnnotations() throws {
        try #expect(SwiftTypeParser.parse(from: "(@autoclosure @escaping (Int) -> ()) -> ()") == SwiftType.swiftBlock(
                returnType: .void,
                parameters: [
                    .block(
                        returnType: .void,
                        parameters: [.int],
                        attributes: [.autoclosure, .escaping]
                    )
                ]
            ))
    }

    /// Variadic parameters are converted into array-types.
    @Test
    func parseBlockTypeWithVariadicParameterEllipsis() throws {
        try #expect(SwiftTypeParser.parse(from: "(Int...) -> ()") == SwiftType.swiftBlock(
                returnType: .void,
                parameters: [.array(.int)]
            ))
    }

    @Test
    func parseBlockTypeTakingBlockType() throws {
        try #expect(SwiftTypeParser.parse(from: "(() -> ()) -> ()") == SwiftType.swiftBlock(
                returnType: .void,
                parameters: [.swiftBlock(returnType: .void)]
            ))
    }

    @Test
    func parseArray() throws {
        try #expect(SwiftTypeParser.parse(from: "[Type1]") == SwiftType.array(.typeName("Type1")))
    }

    @Test
    func parseDirectory() throws {
        try #expect(SwiftTypeParser.parse(from: "[Type1: Type2]") == SwiftType.dictionary(
                key: .typeName("Type1"),
                value: .typeName("Type2")
            ))
    }

    @Test
    func parseGenericType() throws {
        try #expect(SwiftTypeParser.parse(from: "Type<A>") == SwiftType.generic("Type", parameters: [.type(.typeName("A"))]))
        try #expect(SwiftTypeParser.parse(from: "Type<10>") == SwiftType.generic("Type", parameters: [.literal(10)]))
        try #expect(SwiftTypeParser.parse(from: "Type<-10>") == SwiftType.generic("Type", parameters: [.literal(-10)]))
    }

    @Test
    func parseGenericTypeWithinGenericType() throws {
        try #expect(SwiftTypeParser.parse(from: "Type<A<B, 11>>") == SwiftType.generic("Type", parameters: [.type(.generic("A", parameters: [.type(.typeName("B")), .literal(11)]))]))
    }

    @Test
    func parseGenericTypeWithTupleType() throws {
        try #expect(SwiftTypeParser.parse(from: "Type<(A, B)>") == SwiftType.generic(
                "Type",
                parameters: [.type(.tuple([.typeName("A"), .typeName("B")]))]
            ))
    }

    @Test
    func metatypeOfIdentifier() throws {
        try #expect(SwiftTypeParser.parse(from: "TypeA.Type") == SwiftType.metatype(for: .typeName("TypeA")))
    }

    @Test
    func protocolMetatypeOfIdentifier() throws {
        try #expect(SwiftTypeParser.parse(from: "TypeA.Protocol") == SwiftType.metatype(for: .typeName("TypeA")))
    }

    @Test
    func metatypeOfNestedIdentifier() throws {
        try #expect(SwiftTypeParser.parse(from: "TypeA.TypeB.Type") == SwiftType.metatype(for: SwiftType.typeName("TypeA").nested(.typeName("TypeB"))))
    }

    @Test
    func metatypeOfOptionalType() throws {
        try #expect(SwiftTypeParser.parse(from: "TypeA?.Type") == SwiftType.metatype(for: .optional(.typeName("TypeA"))))
    }

    @Test
    func metatypeOfOptionalTypeWithinTupleType() throws {
        try #expect(SwiftTypeParser.parse(from: "(TypeA?).Type") == SwiftType.metatype(for: .optional(.typeName("TypeA"))))
    }

    @Test
    func parseProtocolComposition() throws {
        try #expect(SwiftTypeParser.parse(from: "TypeA & TypeB") == SwiftType.protocolComposition([
                .typeName("TypeA"),
                .typeName("TypeB"),
            ]))
        try #expect(SwiftTypeParser.parse(from: "TypeA & TypeB & TypeC") == SwiftType.protocolComposition([
                .typeName("TypeA"),
                .typeName("TypeB"),
                .typeName("TypeC"),
            ]))
    }

    @Test
    func protocolCompositionWithParenthesizedTypenames() throws {
        try #expect(SwiftTypeParser.parse(from: "TypeA & (TypeB)") == SwiftType.protocolComposition([
                .typeName("TypeA"),
                .typeName("TypeB"),
            ]))
    }

    @Test
    func protocolCompositionWithParenthesizedProtocolComposition() throws {
        try #expect(SwiftTypeParser.parse(from: "TypeA & (TypeB & TypeC)") == SwiftType.protocolComposition([
                .typeName("TypeA"),
                .typeName("TypeB"),
                .typeName("TypeC"),
            ]))
    }

    @Test
    func protocolCompositionStartingWithNestedTypeInTuple() throws {
        try #expect(SwiftTypeParser.parse(from: "(TypeA.TypeB) & TypeC") == SwiftType.protocolComposition([
                .nested(.init(base: .typeName("TypeA"), nested: .typeName("TypeB"))),
                .typeName("TypeC"),
            ]))
    }

    @Test
    func protocolCompositionStartingWithNestedTypeInTupleWithNestedTypeAfter() throws {
        try #expect(SwiftTypeParser.parse(from: "(TypeA.TypeB) & TypeC.TypeD") == SwiftType.protocolComposition([
                .nested(.init(base: .typeName("TypeA"), nested: .typeName("TypeB"))),
                .nested(.init(base: .typeName("TypeC"), nested: .typeName("TypeD"))),
            ]))
    }

    @Test
    func protocolCompositionStartingWithNestedTypeInTupleWithTupledTypeAfter() throws {
        try #expect(SwiftTypeParser.parse(from: "(TypeA.TypeB) & (TypeC)") == SwiftType.protocolComposition([
                .nested(.init(base: .typeName("TypeA"), nested: .typeName("TypeB"))),
                .typeName("TypeC"),
            ]))
    }

    @Test
    func protocolCompositionStartingWithNestedTypeInTupleWithTupledNestedTypeAfter() throws {
        try #expect(SwiftTypeParser.parse(from: "(TypeA.TypeB) & (TypeC.TypeD)") == SwiftType.protocolComposition([
                .nested(.init(base: .typeName("TypeA"), nested: .typeName("TypeB"))),
                .nested(.init(base: .typeName("TypeC"), nested: .typeName("TypeD"))),
            ]))
    }

    @Test
    func protocolCompositionWithNominalTypeInTuple() throws {
        try #expect(SwiftTypeParser.parse(from: "(TypeA) & TypeB") == SwiftType.protocolComposition([
                .typeName("TypeA"),
                .typeName("TypeB"),
            ]))
    }

    @Test
    func protocolCompositionWithProtocolCompositionInTuple() throws {
        try #expect(SwiftTypeParser.parse(from: "(TypeA & TypeB) & TypeC") == SwiftType.protocolComposition([
                .typeName("TypeA"),
                .typeName("TypeB"),
                .typeName("TypeC"),
            ]))
    }

    @Test
    func voidParsesAsTypeAliasOfEmptyTuple() throws {
        try #expect(SwiftTypeParser.parse(from: "Void") == SwiftType.tuple(.empty))
    }

    @Test
    func parseOpaqueType() throws {
        try #expect(SwiftTypeParser.parse(from: "some Protocol") == .opaque(.typeName("Protocol")))
    }

    @Test
    func parseBoxedType() throws {
        try #expect(SwiftTypeParser.parse(from: "any Protocol") == .boxed(.typeName("Protocol")))
    }

    @Test
    func parseParameterPack() throws {
        try #expect(SwiftTypeParser.parse(from: "repeat T") == .parameterPack(.repeat(.typeName("T"))))
        try #expect(SwiftTypeParser.parse(from: "each T") == .parameterPack(.each(.typeName("T"))))
        try #expect(SwiftTypeParser.parse(from: "repeat each T") == .parameterPack(.repeat(.parameterPack(.each(.typeName("T"))))))
        try #expect(SwiftTypeParser.parse(from: "repeat Array<each T>") == .parameterPack(.repeat(.generic("Array", parameters: [.type(.parameterPack(.each(.typeName("T"))))]))))
    }

    @Test
    func parseParameterPackTuple() throws {
        try #expect(SwiftTypeParser.parse(from: "(repeat each T)") == .tuple(.parameterPackExpansion(.parameterPack(.each(.typeName("T"))))))
    }

    @Test
    func parseInlineArray() throws {
        try #expect(SwiftTypeParser.parse(from: "[10 of Int]") == .inlineArray(count: 10, .int))
        try #expect(SwiftTypeParser.parse(from: "[-10 of Int]") == .inlineArray(count: -10, .int))
    }

    // MARK: Error cases

    @Test
    func protocolCompositionWithNominalWithBlockOnRightSideError() throws {
        #expect(throws: Error.self, performing: { try SwiftTypeParser.parse(from: "Type1.Type2 & (Type3.Type4 & Type5.Type6) -> Void") })
    }

    @Test
    func protocolCompositionWithBlockOnRightSideError() throws {
        #expect(throws: Error.self, performing: { try SwiftTypeParser.parse(
                from: "(Type1.Type2) & Type3 & (Type4.Type5 & Type6.Type7) -> Void"
            ) })
    }

    @Test
    func protocolCompositionStartingWithNestedTypeInTupleWithBlockOnRightSideError() throws {
        #expect(throws: Error.self, performing: { try SwiftTypeParser.parse(from: "(TypeA.TypeB) & (TypeC) -> Void") })
    }

    @Test
    func protocolCompositionWithMetatypeOnRightSideError() throws {
        #expect(throws: Error.self, performing: { try SwiftTypeParser.parse(from: "TypeA & TypeC.Type") })
    }

    @Test
    func parseExtraCharacterMessage() throws {
        #expect(throws: Error.self, performing: { try SwiftTypeParser.parse(from: "Type<(A, B))>") })
    }

    @Test
    func parseMissingTypeAfterCommaInGenericSignatureError() throws {
        #expect(throws: Error.self, performing: { try SwiftTypeParser.parse(from: "Type<A, >") })
    }

    @Test
    func cannotUseInoutAsParameterName() throws {
        #expect(throws: Error.self, performing: { try SwiftTypeParser.parse(from: "(inout: Type1) -> Type2") })
        #expect(throws: Error.self, performing: { try SwiftTypeParser.parse(from: "(label inout: Type1) -> Type2") })
    }

    @Test
    func cannotUseInoutAsParameterLabel() throws {
        #expect(throws: Error.self, performing: { try SwiftTypeParser.parse(from: "(inout name: Type1) -> Type2") })
    }

    @Test
    func parseProtocolCompositionInBlockArgument() throws {
        #expect(throws: Error.self, performing: { try SwiftTypeParser.parse(from: "(TypeA & TypeB) -> )") })
    }

    @Test
    func parseProtocolCompositionAfterTupleError() throws {
        #expect(throws: Error.self, performing: { try SwiftTypeParser.parse(from: "(TypeA, TypeB) & TypeC") })
    }

    @Test
    func parseProtocolCompositionAfterNonComposableTypeInTupleError() throws {
        #expect(throws: Error.self, performing: { try SwiftTypeParser.parse(from: "(TypeA.Type) & TypeB") })
    }

    @Test
    func parseEllipsisInTupleError() throws {
        #expect(throws: Error.self, performing: { try SwiftTypeParser.parse(from: "(TypeA...)") })
    }

    @Test
    func parseInoutAfterInoutError() throws {
        #expect(throws: Error.self, performing: { try SwiftTypeParser.parse(from: "(inout inout Int) -> Void") })
    }

    @Test
    func parseInvalidTokenAfterPeriodError() throws {
        #expect(throws: Error.self, performing: { try SwiftTypeParser.parse(from: "(Int).>") })
    }

    @Test
    func parseMissingOfInInlineArrayError() throws {
        #expect(throws: Error.self, performing: { try SwiftTypeParser.parse(from: "[10 Int]") })
    }

    // MARK: - Procedural tests

    /// Tests randomized type constructs that are valid
    @Test
    func randomValidTypeParsing() throws {
        func encoded(_ type: SwiftType) -> String {
            let coder = JSONEncoder()
            let data = try! coder.encode(type)
            return String(decoding: data, as: UTF8.self)
        }

        for i in 0..<100 {
            let seed = 127 * i + i

            let type = SwiftTypePermutator.permute(seed: seed, damp: 0.9999)
            let typeString = type.description

            do {
                let parsed = try SwiftTypeParser.parse(from: typeString)

                #expect(type == parsed, "iteration \(i)")
                if type != parsed {
                    print(
                        """
                        Encoded input type:

                        \(encoded(type))

                        Encoded parsed type:

                        \(encoded(parsed))
                        """
                    )
                    break
                }
            }
            catch {
                Issue.record(
                    "Failed on type \(typeString): \(error)\n\nSerialized type:\n\(encoded(type))"
                )
                return
            }
        }
    }

    /// Chaos test where random sections of an input string are sliced and fed
    /// to the parser to test for possibility of crashers
    @Test
    func randomTypeParsingStability() {
        for i in 0..<100 {
            let seed = 127 * i * i
            let mt = MersenneTwister(seed: UInt32(seed % Int(UInt32.max)))

            let type = SwiftTypePermutator.permute(seed: seed, damp: 0.99)
            var typeString = type.description

            // Slice off the string
            let p1 = mt.randomInt() % (typeString.count)
            let p2 = mt.randomInt() % (typeString.count)

            let start = min(p1, p2)
            let end = max(p1, p2)
            let startIndex = typeString.index(typeString.startIndex, offsetBy: start)
            let endIndex = typeString.index(typeString.startIndex, offsetBy: end)

            typeString = String(typeString[..<startIndex] + typeString[endIndex...])

            do {
                _ = try SwiftTypeParser.parse(from: typeString)
            }
            catch {
                // Ok!
            }
        }
    }
}

/// Creates randomized SwiftType instances, supporting recursive nested type
/// signatures like Generics and Block/Tuple types.
class SwiftTypePermutator {

    public static func permute(seed: Int, damp: Double = 0.2) -> SwiftType {
        let mersenne = MersenneTwister(seed: UInt32(seed % Int(UInt32.max)))
        let context = Context(mersenne: mersenne)

        return SwiftTypePermutator(probability: 1, damp: damp, context: context).swiftType()
            ?? .void
    }

    /// Probability, from 0-1, that calling `swiftType()` will generate a non-nil
    /// return.
    private let probability: Double

    /// Damping factor for growth.
    /// The farther from 0, the higher the likelihood of converging at a small
    /// type.
    ///
    /// Values at 1 can diverge to infinity, while values closer to 0 will result
    /// in shorter types.
    private let damp: Double

    /// Shared mutable context for all child permutators
    private let context: Context

    private init(probability: Double, damp: Double, context: Context) {
        self.probability = probability
        self.damp = damp
        self.context = context
    }

    private func swiftType() -> SwiftType? {
        if probability <= 0 {
            return nil
        }

        if probability == 1 {
            return addTrailingTypeMaybe(oneOf(nominal, tuple, block))
        }

        let res: SwiftType? = oneOf(biasLeft: 1 - probability, { nil }, self.nominal, tuple, block, parameterPack)

        return res.map(addTrailingTypeMaybe)
    }

    private func nominal() -> SwiftType {
        if chanceFromProbability() {
            let types = randomProduceArray(biasToEmpty: 1 - probability) {
                branchProbably(dampModifier: $0)?.nestable()
            }

            if types.count == 1 {
                return .nominal(types[0])
            }
            if types.isEmpty {
                return .nominal(identifier())
            }

            return .protocolComposition(
                .fromCollection(types.map(ProtocolCompositionComponent.nominal))
            )
        }

        if chanceFromProbability() {
            return SwiftType.nested(.init(base: .nominal(nestable()), nested: nestable()))
        }

        return .nominal(nestable())
    }

    private func nestable() -> NominalSwiftType {
        let base = oneOf(biasLeft: 1 - probability, identifier, generic)

        return base
    }

    private func identifier() -> NominalSwiftType {
        return .typeName(randomTypeName())
    }

    private func tuple() -> SwiftType {
        return .tuple(.types(.fromCollection(randomTypes(min: 2).map { .unlabeled($0) })))
    }

    private func block() -> SwiftType {
        // Produce tuple for parameters
        let params = randomTypes(min: 0)
        let ret = randomSubtype() ?? .void

        return SwiftType.swiftBlock(returnType: ret, parameters: params)
    }

    private func parameterPack() -> SwiftType {
        let type = randomSubtype() ?? .void

        if chanceFromProbability() {
            return SwiftType.parameterPack(.repeat(type))
        } else {
            return SwiftType.parameterPack(.each(type))
        }
    }

    private func generic() -> NominalSwiftType {
        let params = randomTypes(min: 1)
        if params.isEmpty {
            return .typeName(randomTypeName())
        }

        return .generic(randomTypeName(), parameters: .fromCollection(params.map(GenericArgumentSwiftType.type)))
    }

    private func addTrailingTypeMaybe(_ type: SwiftType) -> SwiftType {
        return
            oneOf(
                { self.branch().addTrailingTypeMaybe(.metatype(for: type)) },
                { self.branch().addTrailingTypeMaybe(.optional(type)) },
                { self.branch().addTrailingTypeMaybe(.implicitUnwrappedOptional(type)) },
                { type }
            )
    }

    // Helper generators

    private func randomTypeName() -> String {
        context.counter += 1
        return "Type\(context.counter)"
    }

    private func randomTypes(min: Int) -> [SwiftType] {
        var produced = randomProduceArray { branch(dampModifier: $0).swiftType() }

        while produced.count < min {
            produced.append(branch(dampModifier: 1 * damp).swiftType() ?? nominal())
        }

        return produced
    }

    private func randomProduceArray<T>(biasToEmpty: Double = 0, _ producer: (Double) -> T?) -> [T] {
        var values: [T] = []
        var budget = probability * (1 - biasToEmpty)

        while chanceNormal(bellow: budget) {
            guard let v = producer(budget) else {
                break
            }

            values.append(v)

            budget *= 0.7
        }

        return values
    }

    // MARK: Branching and random choosing

    private func oneOf<T>(biasLeft bias: Double = 0, _ generators: () -> T...) -> T {
        let r = random(upTo: generators.count)
        let index = Int(Double(r) * (1 - bias))

        return generators[min(generators.count - 1, index)]()
    }

    private func randomSubtype(dampModifier: Double = 1) -> SwiftType? {
        return branch(dampModifier: damp * dampModifier).swiftType()
    }

    private func branch(dampModifier: Double = 1) -> SwiftTypePermutator {
        return
            SwiftTypePermutator(
                probability: probability * min(1, max(0, damp)),
                damp: damp * dampModifier,
                context: context
            )
    }

    private func branchProbably(dampModifier: Double = 0.8) -> SwiftTypePermutator? {
        if chanceNormal(bellow: probability * damp) {
            return
                SwiftTypePermutator(
                    probability: probability * min(1, max(0, damp)),
                    damp: dampModifier * damp,
                    context: context
                )
        }

        return nil
    }

    // MARK: Randomizer stuff

    private func chanceFromProbability(bias: Double = 0) -> Bool {
        return chanceNormal(bellow: probability * (1 - bias))
    }

    private func chanceNormal(bellow: Double) -> Bool {
        return randomNormal() <= bellow
    }

    private func random(upTo max: Int) -> Int {
        return Int.random(in: 0...max, using: &context.randomNumberGenerator)
    }

    private func randomNormal() -> Double {
        let value = context.randomNumberGenerator.next()
        let double = Double(value) / Double(UInt32.max)

        return double
    }

    // MARK: Context

    private class Context {
        var randomNumberGenerator: RandomNumberGenerator

        // Used to generate unique identifier type names "Type1", "Type2", etc.
        var counter: Int = 0

        init(mersenne: RandomNumberGenerator) {
            self.randomNumberGenerator = mersenne
        }
    }
}
