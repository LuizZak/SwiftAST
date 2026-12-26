import Foundation
import Testing
import SwiftAST

struct SwiftTypeTests {
    @Test
    func descriptionTypeName() {
        #expect(SwiftType.typeName("A").description == "A")
    }

    @Test
    func descriptionGeneric() {
        #expect(SwiftType.generic("A", parameters: [.type(.typeName("B"))]).description == "A<B>")
        #expect(SwiftType.generic("A", parameters: [.type(.typeName("B")), .type(.typeName("C"))]).description == "A<B, C>")
        #expect(SwiftType.generic("A", parameters: [.literal(-1), .literal(1)]).description == "A<-1, 1>")
    }

    @Test
    func descriptionProtocolComposition() {
        // These are not valid and will crash, since protocol compositions require
        // two or more nominal types.
        //
        // XCTAssertEqual(SwiftType.protocolComposition([]).description,
        //                "")
        //
        // XCTAssertEqual(SwiftType.protocolComposition([.typeName("A")]).description,
        //                "A")
        #expect(SwiftType.protocolComposition([.typeName("A"), .typeName("B")]).description == "A & B")
        #expect(SwiftType.protocolComposition([.typeName("A"), .typeName("B"), .typeName("C")]).description == "A & B & C")
    }

    @Test
    func descriptionNestedType() {
        #expect(SwiftType.typeName("A").nested(.typeName("B")).description == "A.B")
        #expect(SwiftType.generic("A", parameters: [.type(.typeName("B"))]).nested(.typeName("C")).description == "A<B>.C")
        #expect(SwiftType.typeName("A").nested(.typeName("B")).nested(.typeName("C")).description == "A.B.C")
    }

    @Test
    func descriptionMetadata() {
        #expect(SwiftType.metatype(for: .typeName("A")).description == "A.Type")
        #expect(SwiftType.metatype(for: .metatype(for: .typeName("A"))).description == "A.Type.Type")
    }

    @Test
    func descriptionTupleType() {
        #expect(SwiftType.tuple(.empty).description == "Void")
        #expect(SwiftType.tuple(.parameterPackExpansion(.parameterPack(.each(.typeName("T"))))).description == "(repeat each T)")

        // This is not valid and will crash, since tuples require either 0, or
        // two or more types
        //
        // XCTAssertEqual(SwiftType.tuple([.typeName("A")]).description,
        //                "(A)")

        #expect(SwiftType.tuple([.typeName("A"), .typeName("B")]).description == "(A, B)")
        #expect(SwiftType.tuple([.typeName("A"), .typeName("B"), .typeName("C")]).description == "(A, B, C)")
    }

    @Test
    func descriptionBlockType() {
        #expect(SwiftType.swiftBlock(returnType: .void).description == "() -> Void")
    }

    @Test
    func descriptionBlockTypeWithReturnType() {
        #expect(SwiftType.swiftBlock(returnType: .typeName("A")).description == "() -> A")
    }

    @Test
    func descriptionBlockTypeWithParameters() {
        #expect(SwiftType.swiftBlock(returnType: .void, parameters: [.typeName("A")]).description == "(A) -> Void")
        #expect(SwiftType.swiftBlock(returnType: .void, parameters: [.typeName("A"), .typeName("B")]).description == "(A, B) -> Void")
    }

    @Test
    func descriptionBlockFull() {
        #expect(
            SwiftType.block(
                returnType: .typeName("A"),
                parameters: [.typeName("B"), .typeName("C")],
                attributes: [.escaping, .autoclosure, .convention(.c)]
            ).description == "@autoclosure @convention(c) @escaping (B, C) -> A"
        )
    }

    @Test
    func descriptionOptionalWithTypeName() {
        #expect(SwiftType.optional(.typeName("A")).description == "A?")
    }

    @Test
    func descriptionOptionalWithProtocolCompositionType() {
        #expect(SwiftType.optional(.protocolComposition([.typeName("A"), .typeName("B")])).description == "(A & B)?")
    }

    @Test
    func descriptionOptionalWithTupleType() {
        #expect(SwiftType.optional(.tuple([.typeName("A"), .typeName("B")])).description == "(A, B)?")
    }

    @Test
    func descriptionOptionalWithBlockTupleType() {
        #expect(
            SwiftType.optional(
                .swiftBlock(returnType: .void, parameters: [.typeName("A"), .typeName("B")])
            ).description == "((A, B) -> Void)?"
        )
    }

    @Test
    func descriptionOptionalWithGenericType() {
        #expect(
            SwiftType.optional(
                .generic("A", parameters: .fromCollection([.type(.typeName("B")), .type(.typeName("C"))]))
            ).description == "A<B, C>?"
        )
    }

    @Test
    func descriptionOptionalWithNestedType() {
        #expect(SwiftType.optional(.typeName("A").nested(.typeName("B"))).description == "A.B?")
    }

    @Test
    func descriptionOptionalWithProtocolComposition() {
        #expect(SwiftType.optional(.protocolComposition([.typeName("A"), .typeName("B")])).description == "(A & B)?")
    }

    @Test
    func descriptionOptionalWithOptionalType() {
        #expect(SwiftType.optional(.optional(.typeName("A"))).description == "A??")
    }

    @Test
    func descriptionImplicitOptionalWithOptionalType() {
        #expect(SwiftType.implicitUnwrappedOptional(.optional(.typeName("A"))).description == "A?!")
    }

    @Test
    func descriptionImplicitOptionalWithTypeName() {
        #expect(SwiftType.implicitUnwrappedOptional(.typeName("A")).description == "A!")
    }

    @Test
    func descriptionArrayType() {
        #expect(SwiftType.array(.typeName("A")).description == "[A]")
    }

    @Test
    func descriptionDictionaryType() {
        #expect(SwiftType.dictionary(key: .typeName("A"), value: .typeName("B")).description == "[A: B]")
    }

    @Test
    func descriptionOpaqueType() {
        #expect(SwiftType.opaque(.typeName("Protocol")).description == "some Protocol")
    }

    @Test
    func descriptionBoxedType() {
        #expect(SwiftType.boxed(.typeName("Protocol")).description == "any Protocol")
    }

    @Test
    func withSameOptionalityAs() {
        #expect(SwiftType.int.withSameOptionalityAs(.any) == .int)
        #expect(SwiftType.int.withSameOptionalityAs(.optional(.any)) == .optional(.int))
        #expect(SwiftType.int.withSameOptionalityAs(.optional(.implicitUnwrappedOptional(.any))) == .optional(.implicitUnwrappedOptional(.int)))
        #expect(SwiftType.optional(.int).withSameOptionalityAs(.any) == .int)
        #expect(
            SwiftType.optional(.int).withSameOptionalityAs(
                .optional(.implicitUnwrappedOptional(.any))
            ) == .optional(.implicitUnwrappedOptional(.int))
        )
    }

    @Test
    func optionalityDepth() {
        #expect(SwiftType.int.optionalityDepth == 0)
        #expect(SwiftType.optional(.int).optionalityDepth == 1)
        #expect(SwiftType.implicitUnwrappedOptional(.int).optionalityDepth == 1)
        #expect(SwiftType.nullabilityUnspecified(.int).optionalityDepth == 1)
        #expect(SwiftType.optional(.optional(.int)).optionalityDepth == 2)
    }

    @Test
    func encode() throws {
        let type = SwiftType.swiftBlock(returnType: .void, parameters: [.array(.string)])

        let encoded = try JSONEncoder().encode(type)
        let decoded = try JSONDecoder().decode(SwiftType.self, from: encoded)

        #expect(type == decoded)
    }

    @Test
    func encodeEmptyTuple() throws {
        let type = SwiftType.tuple(.empty)

        let encoded = try JSONEncoder().encode(type)
        let decoded = try JSONDecoder().decode(SwiftType.self, from: encoded)

        #expect(type == decoded)
    }

    @Test
    func encodeSingleTypeTuple() throws {
        let type = SwiftType.tuple([.int, .string])

        let encoded = try JSONEncoder().encode(type)
        let decoded = try JSONDecoder().decode(SwiftType.self, from: encoded)

        #expect(type == decoded)
    }

    @Test
    func encodeTwoTypedTuple() throws {
        let type = SwiftType.tuple([.int, .string])

        let encoded = try JSONEncoder().encode(type)
        let decoded = try JSONDecoder().decode(SwiftType.self, from: encoded)

        #expect(type == decoded)
    }

    @Test
    func encodeNAryTypedTuple() throws {
        let type = SwiftType.tuple([.int, .string, .float, .double, .any])

        let encoded = try JSONEncoder().encode(type)
        let decoded = try JSONDecoder().decode(SwiftType.self, from: encoded)

        #expect(type == decoded)
    }

    @Test
    func encodeAsNested() throws {
        struct Test: Codable {
            var type: SwiftType
        }

        let test =
            Test(
                type: .swiftBlock(
                    returnType: .implicitUnwrappedOptional(
                        .protocolComposition([.typeName("A"), .typeName("B")])
                    ),
                    parameters: [
                        .generic(
                            "C",
                            parameters: [
                                .type(
                                    .optional(
                                    .typeName("D")
                                        .nested(
                                            .generic("E", parameters: [.type(.typeName("D"))])
                                        )
                                    )
                                )
                            ]
                        )
                    ]
                )
            )

        let encoded = try JSONEncoder().encode(test)
        let decoded = try JSONDecoder().decode(Test.self, from: encoded)

        #expect(test.type == decoded.type)
    }

    @Test
    func oneOrMoreInitializing() {
        let sut = OneOrMore.fromCollection([1, 2, 3])

        #expect(sut == OneOrMore(first: 1, remaining: [2, 3]))
    }

    @Test
    func twoOrMoreInitializing() {
        let sut = TwoOrMore.fromCollection([1, 2, 3])

        #expect(sut == TwoOrMore(first: 1, second: 2, remaining: [3]))
    }

    @Test
    func iterateOneOrMoreOneItem() {
        let sut: OneOrMore<Int> = .one(1)

        let result = Array(sut)

        #expect(result == [1])
    }

    @Test
    func iterateOneOrMore() {
        let sut: OneOrMore<Int> = [1, 2, 3]

        let result = Array(sut)

        #expect(result == [1, 2, 3])
    }

    @Test
    func iterateTwoOrMore() {
        let sut: TwoOrMore<Int> = [1, 2, 3]

        let result = Array(sut)

        #expect(result == [1, 2, 3])
    }

    @Test
    func prependArrayOneOrMore() {
        let sut: OneOrMore<Int> = [1, 2]

        let result = [3, 4] + sut

        #expect(result == [3, 4, 1, 2])
    }

    @Test
    func prependOneOrMore() {
        let sut: OneOrMore<Int> = [1, 2]

        let result = [3, 4] as OneOrMore<Int> + sut

        #expect(result == [3, 4, 1, 2])
    }

    @Test
    func prependArraySingleElementOneOrMore() {
        let sut: OneOrMore<Int> = [1, 2]

        let result = [3] + sut

        #expect(result == [3, 1, 2])
    }

    @Test
    func prependArrayEmptyOneOrMore() {
        let sut: OneOrMore<Int> = [1, 2]

        let result = [] + sut

        #expect(result == [1, 2])
    }

    @Test
    func appendArrayOneOrMore() {
        let sut: OneOrMore<Int> = [1, 2]

        let result = sut + [3, 4]

        #expect(result == [1, 2, 3, 4])
    }

    @Test
    func appendOneOrMore() {
        let sut: OneOrMore<Int> = [1, 2]

        let result = sut + [3, 4] as OneOrMore<Int>

        #expect(result == [1, 2, 3, 4])
    }

    @Test
    func appendArraySingleElementOneOrMore() {
        let sut: OneOrMore<Int> = [1, 2]

        let result = sut + [3]

        #expect(result == [1, 2, 3])
    }

    @Test
    func appendArrayEmptyOneOrMore() {
        let sut: OneOrMore<Int> = [1, 2]

        let result = sut + []

        #expect(result == [1, 2])
    }

    @Test
    func prependArrayTwoOrMore() {
        let sut: TwoOrMore<Int> = [1, 2, 3]

        let result = [4, 5] + sut

        #expect(result == [4, 5, 1, 2, 3])
    }

    @Test
    func prependTwoOrMore() {
        let sut: TwoOrMore<Int> = [1, 2, 3]

        let result = [4, 5] as TwoOrMore<Int> + sut

        #expect(result == [4, 5, 1, 2, 3])
    }

    @Test
    func prependArraySingleElementTwoOrMore() {
        let sut: TwoOrMore<Int> = [1, 2, 3]

        let result = [4] + sut

        #expect(result == [4, 1, 2, 3])
    }

    @Test
    func prependArrayEmptyTwoOrMore() {
        let sut: TwoOrMore<Int> = [1, 2, 3]

        let result = [] + sut

        #expect(result == [1, 2, 3])
    }

    @Test
    func appendArrayTwoOrMore() {
        let sut: TwoOrMore<Int> = [1, 2, 3]

        let result = sut + [4, 5]

        #expect(result == [1, 2, 3, 4, 5])
    }

    @Test
    func appendTwoOrMore() {
        let sut: TwoOrMore<Int> = [1, 2, 3]

        let result = sut + [4, 5] as TwoOrMore<Int>

        #expect(result == [1, 2, 3, 4, 5])
    }

    @Test
    func appendArraySingleElementTwoOrMore() {
        let sut: TwoOrMore<Int> = [1, 2, 3]

        let result = sut + [4]

        #expect(result == [1, 2, 3, 4])
    }

    @Test
    func appendArrayEmptyTwoOrMore() {
        let sut: TwoOrMore<Int> = [1, 2, 3]

        let result = sut + []

        #expect(result == [1, 2, 3])
    }
}
