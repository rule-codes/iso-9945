#if Socket
    extension ISO.`9945`.Kernel.Socket.Accept {

        @frozen
        public struct Result: ~Copyable, Sendable {

            public var descriptor: ISO.`9945`.Kernel.Descriptor

            public var address: ISO.`9945`.Kernel.Socket.Address.Storage

            public var length: ISO.`9945`.Kernel.Socket.Address.Length

            @inlinable
            package init(
                descriptor: consuming ISO.`9945`.Kernel.Descriptor,
                address: ISO.`9945`.Kernel.Socket.Address.Storage,
                length: ISO.`9945`.Kernel.Socket.Address.Length
            ) {
                self.descriptor = descriptor
                self.address = address
                self.length = length
            }
        }
    }
#endif
