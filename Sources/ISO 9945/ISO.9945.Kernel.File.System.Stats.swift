import Product_Macro

extension ISO.`9945`.Kernel.File.System {

    @Memberwise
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

        @Default(nil)
        public let fsTypeName: Swift::String?
    }
}
