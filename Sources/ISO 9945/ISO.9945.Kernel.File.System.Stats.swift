extension ISO.`9945`.Kernel.File.System {

    public struct Stats: Sendable, Equatable, Hashable {

        public let options: ISO.`9945`.Kernel.File.System.Options

        public let type: ISO.`9945`.Kernel.File.System.Kind?

        public let blockSize: ISO.`9945`.Kernel.File.System.Block.Size

        public let blocks: ISO.`9945`.Kernel.File.System.Block.Count

        public let freeBlocks: ISO.`9945`.Kernel.File.System.Block.Count

        public let availableBlocks: ISO.`9945`.Kernel.File.System.Block.Count

        public let files: ISO.`9945`.Kernel.File.System.File.Count

        public let freeFiles: ISO.`9945`.Kernel.File.System.File.Count

        public let fsid: ISO.`9945`.Kernel.File.System.ID

        public let nameMax: ISO.`9945`.Kernel.File.System.Name.Length

        public let fsTypeName: Swift::String?

        public init(
            options: ISO.`9945`.Kernel.File.System.Options,
            type: ISO.`9945`.Kernel.File.System.Kind?,
            blockSize: ISO.`9945`.Kernel.File.System.Block.Size,
            blocks: ISO.`9945`.Kernel.File.System.Block.Count,
            freeBlocks: ISO.`9945`.Kernel.File.System.Block.Count,
            availableBlocks: ISO.`9945`.Kernel.File.System.Block.Count,
            files: ISO.`9945`.Kernel.File.System.File.Count,
            freeFiles: ISO.`9945`.Kernel.File.System.File.Count,
            fsid: ISO.`9945`.Kernel.File.System.ID,
            nameMax: ISO.`9945`.Kernel.File.System.Name.Length,
            fsTypeName: Swift::String? = nil
        ) {
            self.options = options
            self.type = type
            self.blockSize = blockSize
            self.blocks = blocks
            self.freeBlocks = freeBlocks
            self.availableBlocks = availableBlocks
            self.files = files
            self.freeFiles = freeFiles
            self.fsid = fsid
            self.nameMax = nameMax
            self.fsTypeName = fsTypeName
        }
    }
}
