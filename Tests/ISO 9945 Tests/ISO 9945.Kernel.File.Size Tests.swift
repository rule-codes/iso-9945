import Error
import ISO_9945_Kernel_Test_Support
import Path
import Tagged
import Testing

enum `ISO 9945.Kernel.File.Size Tests` {}

extension `ISO 9945.Kernel.File.Size Tests` {
    @Suite
    struct `File Size Tests` {

        @Test
        func `Size from integer literal`() {
            let size: ISO.`9945`.Kernel.File.Size = 4096
            #expect(size == 4096)
        }

        @Test
        func `Size from Int`() {
            let size = ISO.`9945`.Kernel.File.Size(100)
            #expect(size == 100)
        }

        @Test
        func `Size from Int64`() {
            let size = ISO.`9945`.Kernel.File.Size(Int64(5000))
            #expect(size == 5000)
        }

        @Test
        func `Size from UInt64`() {
            let size = ISO.`9945`.Kernel.File.Size(UInt64(8192))
            #expect(size == 8192)
        }

        @Test
        func `Size from pages`() throws {
            let pageSizeBytes = Memory.Page.size.underlying.rawValue
            let size = ISO.`9945`.Kernel.File.Size(pages: 2, pageSize: pageSizeBytes)
            let expectedBytes = 2 * Int(Memory.Page.size)
            #expect(size.underlying == Int64(expectedBytes))
        }

        @Test
        func `zero constant`() {
            #expect(ISO.`9945`.Kernel.File.Size.zero == 0)
        }

        @Test
        func `kilobyte constant`() {
            #expect(ISO.`9945`.Kernel.File.Size.kilobyte == 1024)
        }

        @Test
        func `megabyte constant`() {
            #expect(ISO.`9945`.Kernel.File.Size.megabyte.underlying == 1024 * 1024)
        }

        @Test
        func `gigabyte constant`() {
            #expect(ISO.`9945`.Kernel.File.Size.gigabyte.underlying == 1024 * 1024 * 1024)
        }

        @Test
        func `page constant`() throws {
            let pageSizeBytes = Memory.Page.size.underlying.rawValue
            let pageSize = ISO.`9945`.Kernel.File.Size.page(size: pageSizeBytes)
            #expect(pageSize.underlying == Int64(pageSizeBytes))
        }

        @Test
        func `isZero for zero size`() {
            #expect(ISO.`9945`.Kernel.File.Size.zero.isZero)
        }

        @Test
        func `isZero for non-zero size`() {
            let size: ISO.`9945`.Kernel.File.Size = 100
            #expect(!size.isZero)
        }

        @Test
        func `isPositive for positive size`() {
            let size: ISO.`9945`.Kernel.File.Size = 100
            #expect(size.isPositive)
        }

        @Test
        func `isPositive for zero`() {
            #expect(!ISO.`9945`.Kernel.File.Size.zero.isPositive)
        }

        @Test
        func `Size plus Size`() {
            let a: ISO.`9945`.Kernel.File.Size = 1000
            let b: ISO.`9945`.Kernel.File.Size = 2000
            let result = a + b
            #expect(result == 3000)
        }

        @Test
        func `Size minus Size`() {
            let a: ISO.`9945`.Kernel.File.Size = 3000
            let b: ISO.`9945`.Kernel.File.Size = 1000
            let result = a - b
            #expect(result == 2000)
        }

        @Test
        func `Int from Size`() {
            let size: ISO.`9945`.Kernel.File.Size = 4096
            let intValue = Int(size)
            #expect(intValue == 4096)
        }

        @Test
        func `Size is Equatable`() {
            let a: ISO.`9945`.Kernel.File.Size = 4096
            let b: ISO.`9945`.Kernel.File.Size = 4096
            let c: ISO.`9945`.Kernel.File.Size = 8192
            #expect(a == b)
            #expect(a != c)
        }

        @Test
        func `Size is Hashable`() {
            var set = Set<ISO.`9945`.Kernel.File.Size>()
            set.insert(ISO.`9945`.Kernel.File.Size(1024))
            set.insert(ISO.`9945`.Kernel.File.Size(2048))
            set.insert(ISO.`9945`.Kernel.File.Size(1024))
            #expect(set.count == 2)
        }

        @Test
        func `Size is Sendable`() {
            let size: any Sendable = ISO.`9945`.Kernel.File.Size(4096)
            #expect(size is ISO.`9945`.Kernel.File.Size)
        }

        @Test
        func `Size is Comparable`() {
            let a: ISO.`9945`.Kernel.File.Size = 1024
            let b: ISO.`9945`.Kernel.File.Size = 2048
            #expect(a < b)
            #expect(b > a)
        }
    }
}

extension `ISO 9945.Kernel.File.Size Tests` {
    @Suite
    struct `Alignment` {
        @Test
        func `a size rounds to the alignment in both directions`() throws {
            let alignment = try Memory.Alignment(Cardinal(4096))
            let size = ISO.`9945`.Kernel.File.Size(5000)
            #expect(!size.isAligned(to: alignment))
            #expect(size.alignedDown(to: alignment) == ISO.`9945`.Kernel.File.Size(4096))
            #expect(size.alignedUp(to: alignment) == ISO.`9945`.Kernel.File.Size(8192))
            #expect(ISO.`9945`.Kernel.File.Size(8192).isAligned(to: alignment))
        }

        @Test
        func `a size from pages and from an unsigned count`() {
            #expect(ISO.`9945`.Kernel.File.Size(pages: Cardinal(3), pageSize: 4096) == ISO.`9945`.Kernel.File.Size(12288))
            #expect(ISO.`9945`.Kernel.File.Size(UInt64(7)) == ISO.`9945`.Kernel.File.Size(7))
            #expect(ISO.`9945`.Kernel.File.Size.page(size: 4096) == ISO.`9945`.Kernel.File.Size(4096))
        }
    }
}
