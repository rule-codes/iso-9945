import ISO_9945_Kernel_Test_Support
import Tagged
import Testing

enum `ISO.9945.Kernel.File.System.Stats Tests` {}

extension `ISO.9945.Kernel.File.System.Stats Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.9945.Kernel.File.System.Stats Tests`.Test.Unit {
    @Test
    func `Statfs memberwise init`() {
        let fs = ISO.`9945`.Kernel.File.System.Stats(
            options: [],
            type: ISO.`9945`.Kernel.File.System.Kind(0x1234),
            blockSize: 4096,
            blocks: 1_000_000,
            freeBlocks: 500000,
            availableBlocks: 400000,
            files: 100000,
            freeFiles: 50000,
            fsid: 0xABCD,
            nameMax: 255
        )

        #expect(fs.type == ISO.`9945`.Kernel.File.System.Kind(0x1234))
        #expect(fs.blockSize == 4096)
        #expect(fs.blocks == 1_000_000)
        #expect(fs.freeBlocks == 500000)
        #expect(fs.availableBlocks == 400000)
        #expect(fs.files == 100000)
        #expect(fs.freeFiles == 50000)
        #expect(fs.fsid == 0xABCD)
        #expect(fs.nameMax == 255)
        #expect(fs.fsTypeName == nil)
    }

    @Test
    func `stats of a source that states no type have none and differ from those of type 0`() {
        func stats(type: ISO.`9945`.Kernel.File.System.Kind?) -> ISO.`9945`.Kernel.File.System.Stats {
            ISO.`9945`.Kernel.File.System.Stats(
                options: [],
                type: type,
                blockSize: 4096,
                blocks: 1000,
                freeBlocks: 500,
                availableBlocks: 400,
                files: 100,
                freeFiles: 50,
                fsid: 1,
                nameMax: 255
            )
        }
        #expect(stats(type: nil).type == nil)
        #expect(stats(type: nil) != stats(type: ISO.`9945`.Kernel.File.System.Kind(0)))
    }

    @Test
    func `Statfs with fsTypeName`() {
        let fs = ISO.`9945`.Kernel.File.System.Stats(
            options: [],
            type: ISO.`9945`.Kernel.File.System.Kind(0x1234),
            blockSize: 4096,
            blocks: 1_000_000,
            freeBlocks: 500000,
            availableBlocks: 400000,
            files: 100000,
            freeFiles: 50000,
            fsid: 0xABCD,
            nameMax: 255,
            fsTypeName: "apfs"
        )

        #expect(fs.fsTypeName == "apfs")
    }

    @Test
    func `Statfs is equatable`() {
        let fs1 = ISO.`9945`.Kernel.File.System.Stats(
            options: [],
            type: ISO.`9945`.Kernel.File.System.Kind(1),
            blockSize: 4096,
            blocks: 1000,
            freeBlocks: 500,
            availableBlocks: 400,
            files: 100,
            freeFiles: 50,
            fsid: 1,
            nameMax: 255
        )

        let fs2 = ISO.`9945`.Kernel.File.System.Stats(
            options: [],
            type: ISO.`9945`.Kernel.File.System.Kind(1),
            blockSize: 4096,
            blocks: 1000,
            freeBlocks: 500,
            availableBlocks: 400,
            files: 100,
            freeFiles: 50,
            fsid: 1,
            nameMax: 255
        )

        let fs3 = ISO.`9945`.Kernel.File.System.Stats(
            options: [],
            type: ISO.`9945`.Kernel.File.System.Kind(2),
            blockSize: 4096,
            blocks: 1000,
            freeBlocks: 500,
            availableBlocks: 400,
            files: 100,
            freeFiles: 50,
            fsid: 1,
            nameMax: 255
        )

        #expect(fs1 == fs2)
        #expect(fs1 != fs3)
    }

    @Test
    func `Statfs is hashable`() {
        let fs1 = ISO.`9945`.Kernel.File.System.Stats(
            options: [],
            type: ISO.`9945`.Kernel.File.System.Kind(1),
            blockSize: 4096,
            blocks: 1000,
            freeBlocks: 500,
            availableBlocks: 400,
            files: 100,
            freeFiles: 50,
            fsid: 1,
            nameMax: 255
        )

        let fs2 = ISO.`9945`.Kernel.File.System.Stats(
            options: [],
            type: ISO.`9945`.Kernel.File.System.Kind(2),
            blockSize: 4096,
            blocks: 1000,
            freeBlocks: 500,
            availableBlocks: 400,
            files: 100,
            freeFiles: 50,
            fsid: 1,
            nameMax: 255
        )

        var set = Set<ISO.`9945`.Kernel.File.System.Stats>()
        set.insert(fs1)
        set.insert(fs1)
        set.insert(fs2)

        #expect(set.count == 2)
    }
}

extension `ISO.9945.Kernel.File.System.Stats Tests`.Test.Unit {
    @Test
    func `availableBlocks <= freeBlocks (typical)`() {

        let fs = ISO.`9945`.Kernel.File.System.Stats(
            options: [],
            type: ISO.`9945`.Kernel.File.System.Kind(1),
            blockSize: 4096,
            blocks: 1000,
            freeBlocks: 500,
            availableBlocks: 400,
            files: 100,
            freeFiles: 50,
            fsid: 1,
            nameMax: 255
        )

        #expect(fs.availableBlocks <= fs.freeBlocks)
    }
}
