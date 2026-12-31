extension ISO.`9945`.Kernel.File {

    @frozen
    public struct Handle: ~Copyable {

        public let descriptor: ISO.`9945`.Kernel.Descriptor

        public init(descriptor: consuming ISO.`9945`.Kernel.Descriptor) {
            self.descriptor = descriptor
        }
    }
}

extension ISO.`9945`.Kernel.File.Handle: Swift.Equatable {}
extension ISO.`9945`.Kernel.File.Handle: Swift.Hashable {}
