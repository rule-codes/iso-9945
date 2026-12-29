#if Socket

    extension ISO.`9945`.Kernel.Socket.Interface {

        public struct Assignment: Sendable {

            public let address: ISO.`9945`.Kernel.Socket.Address.Storage

            public let netmask: ISO.`9945`.Kernel.Socket.Address.Storage?

            public let broadcast: ISO.`9945`.Kernel.Socket.Address.Storage?

            public let destination: ISO.`9945`.Kernel.Socket.Address.Storage?
        }
    }
#endif
