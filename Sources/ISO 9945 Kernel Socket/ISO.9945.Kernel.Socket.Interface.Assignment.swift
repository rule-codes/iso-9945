#if Socket

    extension ISO.`9945`.Kernel.Socket.Interface {

        public struct Assignment: Sendable {

            public let address: ISO.`9945`.Kernel.Socket.Address.Storage

            public let netmask: ISO.`9945`.Kernel.Socket.Address.Storage?

            public let broadcast: ISO.`9945`.Kernel.Socket.Address.Storage?

            public let destination: ISO.`9945`.Kernel.Socket.Address.Storage?
        }
    }

    extension ISO.`9945`.Kernel.Socket.Interface.Assignment {

        internal init(
            address: ISO.`9945`.Kernel.Socket.Address.Storage,
            netmask: ISO.`9945`.Kernel.Socket.Address.Storage,
            peer: ISO.`9945`.Kernel.Socket.Address.Storage,
            isMasked: Bool,
            kind: Int32
        ) {
            self.init(
                address: address,
                netmask: isMasked ? netmask : nil,
                broadcast: kind == 1 ? peer : nil,
                destination: kind == 2 ? peer : nil
            )
        }
    }
#endif
