import SwiftAST
import Testing

struct AccessLevelTests {
    @Test
    func isMoreAccessibleThan() {
        #expect(AccessLevel.open.isMoreAccessible(than: .private))
        #expect(AccessLevel.open.isMoreAccessible(than: .fileprivate))
        #expect(AccessLevel.open.isMoreAccessible(than: .internal))
        #expect(!AccessLevel.open.isMoreAccessible(than: .public))
        #expect(!AccessLevel.open.isMoreAccessible(than: .open))

        #expect(AccessLevel.public.isMoreAccessible(than: .private))
        #expect(AccessLevel.public.isMoreAccessible(than: .fileprivate))
        #expect(AccessLevel.public.isMoreAccessible(than: .internal))
        #expect(!AccessLevel.public.isMoreAccessible(than: .public))
        #expect(!AccessLevel.public.isMoreAccessible(than: .open))

        #expect(AccessLevel.internal.isMoreAccessible(than: .private))
        #expect(AccessLevel.internal.isMoreAccessible(than: .fileprivate))
        #expect(!AccessLevel.internal.isMoreAccessible(than: .internal))
        #expect(!AccessLevel.internal.isMoreAccessible(than: .public))
        #expect(!AccessLevel.internal.isMoreAccessible(than: .open))

        #expect(AccessLevel.fileprivate.isMoreAccessible(than: .private))
        #expect(!AccessLevel.fileprivate.isMoreAccessible(than: .fileprivate))
        #expect(!AccessLevel.fileprivate.isMoreAccessible(than: .internal))
        #expect(!AccessLevel.fileprivate.isMoreAccessible(than: .public))
        #expect(!AccessLevel.fileprivate.isMoreAccessible(than: .open))

        #expect(!AccessLevel.private.isMoreAccessible(than: .private))
        #expect(!AccessLevel.private.isMoreAccessible(than: .fileprivate))
        #expect(!AccessLevel.private.isMoreAccessible(than: .internal))
        #expect(!AccessLevel.private.isMoreAccessible(than: .public))
        #expect(!AccessLevel.private.isMoreAccessible(than: .open))
    }
}
