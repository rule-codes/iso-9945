extension ISO.`9945`.Kernel.File {

    @frozen
    public struct Handle: ~Copyable, Sendable {

        public let descriptor: ISO.`9945`.Kernel.Descriptor

        public init(descriptor: consuming ISO.`9945`.Kernel.Descriptor) {
            self.descriptor = descriptor
        }
    }
}
